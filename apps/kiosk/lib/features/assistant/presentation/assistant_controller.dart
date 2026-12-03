import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/assistant_repository.dart';
import '../data/services/connectivity_monitor.dart';
import '../data/services/voice_service.dart';
import '../models/assistant_reply.dart';
import '../models/chat_message.dart';
import '../models/conversation_turn.dart';
import 'assistant_conversation_store.dart';
import 'assistant_strings.dart';

/// What the assistant is doing right now. Drives the header status pill.
enum AssistantStatus { ready, listening, thinking, speaking }

class AssistantController extends ChangeNotifier {
  AssistantController({
    required AssistantRepository repository,
    required this._voiceService,
    AssistantRepository? offlineRepository,
    AssistantConversationStore? conversationStore,
    ConnectivityMonitor? connectivityMonitor,
    bool initialIsArabic = true,
    bool initialIsDemoMode = false,
  }) : _repository = repository,
       _offlineRepository = offlineRepository ?? repository,
       _connectivity = connectivityMonitor ?? ConnectivityMonitor(),
       _conversationStore = conversationStore ?? AssistantConversationStore(),
       _initialIsArabic = initialIsArabic,
       _isArabic = conversationStore?.languageIsArabic ?? initialIsArabic,
       _isDemoMode = initialIsDemoMode {
    _conversationStore.languageIsArabic ??= _isArabic;
    ensureGreeting();
    _connectivityReady = _connectivity.start(_handleConnectivityChanged);
  }

  final AssistantRepository _repository;
  final AssistantRepository _offlineRepository;
  final VoiceService _voiceService;
  final AssistantConversationStore _conversationStore;
  final bool _initialIsArabic;

  final ConnectivityMonitor _connectivity;
  late final Future<void> _connectivityReady;

  bool _isArabic;
  bool _isDemoMode;
  bool _isOffline = false;
  bool _isLoading = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  String? _speakingMessageId;
  bool _disposed = false;
  AssistantRepository? _activeRepository;

  /// Incremented whenever a request is cancelled or the conversation resets.
  /// Late responses from an older request are ignored.
  int _requestGeneration = 0;

  bool get isArabic => _isArabic;
  AssistantStrings get strings => AssistantStrings(isArabic: _isArabic);

  List<ChatMessage> get messages =>
      List.unmodifiable(_conversationStore.messages);
  bool get isLoading => _isLoading;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isDemoMode => _isDemoMode;
  bool get isOffline => _isOffline;
  String? get speakingMessageId => _speakingMessageId;
  AssistantReply? get lastReply => _conversationStore.lastReply;
  AssistantReply? replyFor(String messageId) =>
      _conversationStore.repliesByMessageId[messageId];
  String? get errorMessageId => _conversationStore.errorMessageId;

  bool get canRetry =>
      _conversationStore.errorMessageId != null &&
      _conversationStore.lastUserText != null &&
      !_isLoading;

  AssistantStatus get status {
    if (_isListening) return AssistantStatus.listening;
    if (_isLoading) return AssistantStatus.thinking;
    if (_isSpeaking) return AssistantStatus.speaking;
    return AssistantStatus.ready;
  }

  void _handleConnectivityChanged(bool isOnline) {
    final offline = !isOnline;
    if (_isOffline == offline) return;

    _isOffline = offline;
    _notify();
  }

  Future<void> checkConnectivity() async {
    final online = await _connectivity.checkNow();
    _handleConnectivityChanged(online);
  }

  void toggleDemoMode() {
    _isDemoMode = !_isDemoMode;
    _notify();
  }

  void toggleLanguage() {
    _isArabic = !_isArabic;
    _conversationStore.languageIsArabic = _isArabic;

    if (_conversationStore.messages.length == 1 &&
        !_conversationStore.messages.first.isFromUser) {
      final previous = _conversationStore.messages.first;
      _conversationStore.messages[0] = ChatMessage(
        id: previous.id,
        text: strings.greeting,
        sender: MessageSender.assistant,
        timestamp: previous.timestamp,
      );
    }
    _notify();
  }

  List<ConversationTurn> _buildHistory() {
    final messages = _conversationStore.messages;
    if (messages.length <= 1) return const [];

    return [
      for (final message in messages.skip(1))
        if (message.id != _conversationStore.errorMessageId)
          ConversationTurn(
            role: message.isFromUser
                ? ConversationRole.user
                : ConversationRole.assistant,
            content: message.text,
          ),
    ];
  }

  void ensureGreeting() {
    _conversationStore.languageIsArabic ??= _isArabic;
    if (_conversationStore.messages.isEmpty) {
      _addGreeting();
      _notify();
    }
  }

  void _addGreeting() {
    _addMessage(text: strings.greeting, sender: MessageSender.assistant);
  }

  ChatMessage _addMessage({
    required String text,
    required MessageSender sender,
  }) {
    final now = DateTime.now();

    final message = ChatMessage(
      id: '${now.microsecondsSinceEpoch}-${sender.name}',
      text: text,
      sender: sender,
      timestamp: now,
    );

    _conversationStore.addMessage(message);
    return message;
  }

  Future<void> sendTextMessage(String text, {bool autoSpeak = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    final generation = _requestGeneration;
    final history = _buildHistory();
    _conversationStore.lastUserText = trimmed;
    _conversationStore.errorMessageId = null;

    _addMessage(text: trimmed, sender: MessageSender.user);

    _isLoading = true;
    _notify();

    try {
      await _connectivityReady;
      if (generation != _requestGeneration) return;

      final activeRepository = (_isDemoMode || _isOffline)
          ? _offlineRepository
          : _repository;
      _activeRepository = activeRepository;

      final reply = await activeRepository.sendMessage(
        trimmed,
        history: history,
      );
      if (generation != _requestGeneration) return;

      final added = _addMessage(
        text: reply.text,
        sender: MessageSender.assistant,
      );
      _conversationStore.setReply(added.id, reply);

      // Prepare audio in the background so Listen can start faster.
      if (autoSpeak) {
        _isLoading = false;
        _notify();
        await _speak(reply.text, messageId: added.id);
      } else {
        unawaited(_voiceService.prepareSpeech(reply.text));
      }
    } catch (_) {
      if (generation != _requestGeneration) return;

      final failure = AssistantReply(
        text: strings.failureText,
        status: AssistantReplyStatus.noAnswer,
      );
      final failedMessage = _addMessage(
        text: failure.text,
        sender: MessageSender.assistant,
      );
      _conversationStore.setReply(failedMessage.id, failure);
      _conversationStore.errorMessageId = failedMessage.id;
    } finally {
      if (generation == _requestGeneration) {
        _activeRepository = null;
        _isLoading = false;
        _notify();
      }
    }
  }

  /// Cancels the in-flight model request and leaves the student's question in
  /// the conversation with a retry action. The repository aborts HTTP where
  /// supported; stale responses are ignored even for mock/custom repositories.
  void stopGeneration() {
    if (!_isLoading) return;

    _requestGeneration++;
    _cancelActiveRepositoryRequest();
    _isLoading = false;

    final stopped = AssistantReply(
      text: strings.generationStoppedText,
      status: AssistantReplyStatus.noAnswer,
    );
    final stoppedMessage = _addMessage(
      text: stopped.text,
      sender: MessageSender.assistant,
    );
    _conversationStore.setReply(stoppedMessage.id, stopped);
    _conversationStore.errorMessageId = stoppedMessage.id;

    _notify();
  }

  void _cancelActiveRepositoryRequest() {
    final repository = _activeRepository;
    if (repository is CancellableAssistantRepository) {
      repository.cancelPendingRequest();
    }
    _activeRepository = null;
  }

  Future<void> retryLast() async {
    final text = _conversationStore.lastUserText;
    final errorId = _conversationStore.errorMessageId;
    if (!canRetry || text == null || errorId == null) return;

    _conversationStore.removeMessage(errorId);
    if (_conversationStore.messages.isNotEmpty &&
        _conversationStore.messages.last.isFromUser) {
      _conversationStore.messages.removeLast();
    }

    _conversationStore.errorMessageId = null;
    await sendTextMessage(text);
  }

  Future<String> listenToText() async {
    if (_isListening || _isLoading || _isSpeaking) return '';

    final generation = _requestGeneration;
    _isListening = true;
    _notify();

    String spokenText = '';
    try {
      spokenText = await _voiceService.listen(isArabic: _isArabic);
    } catch (_) {
      spokenText = '';
    } finally {
      if (generation == _requestGeneration) {
        _isListening = false;
        _notify();
      }
    }

    if (generation != _requestGeneration) return '';
    return spokenText.trim();
  }

  Future<void> stopVoiceListening() async {
    if (!_isListening) return;
    await _voiceService.stopListening();
  }

  Future<void> stopSpeaking() async {
    if (!_isSpeaking) return;
    await _voiceService.stopSpeaking();
    _isSpeaking = false;
    _speakingMessageId = null;
    _notify();
  }

  Future<void> speakMessage(ChatMessage message) async {
    if (_isSpeaking && _speakingMessageId == message.id) {
      await stopSpeaking();
      return;
    }
    if (_isListening || _isLoading || _isSpeaking) return;
    await _speak(message.text, messageId: message.id);
  }

  Future<void> _speak(String text, {String? messageId}) async {
    final generation = _requestGeneration;

    _isSpeaking = true;
    _speakingMessageId = messageId;
    _notify();

    try {
      await _voiceService.speak(text);
    } catch (_) {
      // Keep the written answer if voice output fails.
    } finally {
      if (generation == _requestGeneration) {
        _isSpeaking = false;
        _speakingMessageId = null;
        _notify();
      }
    }
  }

  /// Clears the current conversation but keeps the selected language.
  /// Used for the student's explicit New Chat action.
  void clearConversation() {
    _requestGeneration++;
    _cancelActiveRepositoryRequest();
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _voiceService.clearSpeechCache();

    _isLoading = false;
    _isListening = false;
    _isSpeaking = false;
    _speakingMessageId = null;

    _conversationStore.resetConversation();
    _addGreeting();
    _notify();
  }

  /// Starts a clean student session after the previous session has ended.
  /// Unlike New Chat, this also restores the default kiosk language.
  void resetForNewSession() {
    _requestGeneration++;
    _cancelActiveRepositoryRequest();
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _voiceService.clearSpeechCache();

    _isLoading = false;
    _isListening = false;
    _isSpeaking = false;
    _speakingMessageId = null;

    _conversationStore.clearForEndedSession();
    _isArabic = _initialIsArabic;
    _conversationStore.languageIsArabic = _isArabic;
    _addGreeting();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_isLoading) {
      stopGeneration();
    }
    _disposed = true;
    _connectivity.dispose();
    _cancelActiveRepositoryRequest();
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _voiceService.clearSpeechCache();
    final repository = _repository;
    if (repository is CloseableAssistantRepository) {
      repository.close();
    }
    final offlineRepository = _offlineRepository;
    if (offlineRepository is CloseableAssistantRepository &&
        !identical(offlineRepository, repository)) {
      offlineRepository.close();
    }
    super.dispose();
  }
}
