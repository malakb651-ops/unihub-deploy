import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/assistant_repository.dart';
import '../data/services/connectivity_monitor.dart';
import '../data/services/voice_service.dart';
import '../models/assistant_reply.dart';
import '../models/chat_message.dart';
import '../models/conversation_turn.dart';
import 'assistant_strings.dart';

/// What the assistant is doing right now. Drives the header status pill.
enum AssistantStatus { ready, listening, thinking, speaking }

class AssistantController extends ChangeNotifier {
  final AssistantRepository _repository;
  final AssistantRepository _offlineRepository;
  final VoiceService _voiceService;

  final ConnectivityMonitor _connectivity = ConnectivityMonitor();
  late final Future<void> _connectivityReady;

  AssistantController({
    required AssistantRepository repository,
    required VoiceService voiceService,
    AssistantRepository? offlineRepository,
    bool initialIsArabic = true,
    bool initialIsDemoMode = false,
  }) : _repository = repository,
       _offlineRepository = offlineRepository ?? repository,
       _voiceService = voiceService,
       _isArabic = initialIsArabic,
       _isDemoMode = initialIsDemoMode {
    _addGreeting();
    _connectivityReady = _connectivity.start(_handleConnectivityChanged);
  }

  final List<ChatMessage> _messages = [];
  final Map<String, AssistantReply> _repliesByMessageId = {};

  bool _isArabic;
  bool _isDemoMode;
  bool _isOffline = false;
  bool _isLoading = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  String? _speakingMessageId;
  bool _disposed = false;

  /// Bumped when the conversation is cleared, so a late reply from the old
  /// conversation is dropped instead of landing in the new one.
  int _session = 0;

  AssistantReply? _lastReply;
  String? _lastUserText;
  String? _errorMessageId;

  bool get isArabic => _isArabic;
  AssistantStrings get strings => AssistantStrings(isArabic: _isArabic);

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isDemoMode => _isDemoMode;
  bool get isOffline => _isOffline;
  String? get speakingMessageId => _speakingMessageId;
  AssistantReply? get lastReply => _lastReply;
  AssistantReply? replyFor(String messageId) => _repliesByMessageId[messageId];
  String? get errorMessageId => _errorMessageId;

  bool get canRetry =>
      _errorMessageId != null && _lastUserText != null && !_isLoading;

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
    if (_messages.length == 1 && !_messages.first.isFromUser) {
      _messages[0] = ChatMessage(
        id: _messages[0].id,
        text: strings.greeting,
        sender: MessageSender.assistant,
        timestamp: _messages[0].timestamp,
      );
    }
    _notify();
  }

  List<ConversationTurn> _buildHistory() {
    if (_messages.length <= 1) return const [];

    return [
      for (final message in _messages.skip(1))
        if (message.id != _errorMessageId)
          ConversationTurn(
            role: message.isFromUser
                ? ConversationRole.user
                : ConversationRole.assistant,
            content: message.text,
          ),
    ];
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

    _messages.add(message);
    return message;
  }

  Future<void> sendTextMessage(String text, {bool autoSpeak = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    final session = _session;
    final history = _buildHistory();
    _lastUserText = trimmed;
    _errorMessageId = null;

    _addMessage(text: trimmed, sender: MessageSender.user);

    _isLoading = true;
    _notify();

    try {
      await _connectivityReady;
      if (session != _session) return;

      final activeRepository = (_isDemoMode || _isOffline)
          ? _offlineRepository
          : _repository;

      final reply = await activeRepository.sendMessage(
        trimmed,
        history: history,
      );
      if (session != _session) return;

      _lastReply = reply;
      final added = _addMessage(
        text: reply.text,
        sender: MessageSender.assistant,
      );
      _repliesByMessageId[added.id] = reply;

      // Prepare audio in the background so Listen can start faster.
      if (autoSpeak) {
        _isLoading = false;
        _notify();
        await _speak(reply.text, messageId: added.id);
      } else {
        unawaited(_voiceService.prepareSpeech(reply.text));
      }
    } catch (_) {
      if (session != _session) return;

      final failure = AssistantReply(text: strings.failureText);
      _lastReply = failure;

      _errorMessageId = _addMessage(
        text: failure.text,
        sender: MessageSender.assistant,
      ).id;
    } finally {
      if (session == _session) {
        _isLoading = false;
        _notify();
      }
    }
  }

  Future<void> retryLast() async {
    final text = _lastUserText;
    if (!canRetry || text == null) return;

    _messages.removeWhere((message) => message.id == _errorMessageId);
    if (_messages.isNotEmpty && _messages.last.isFromUser) {
      _messages.removeLast();
    }

    _errorMessageId = null;
    _lastReply = null;

    await sendTextMessage(text);
  }

  Future<String> listenToText() async {
    if (_isListening || _isLoading || _isSpeaking) return '';

    final session = _session;
    _isListening = true;
    _notify();

    String spokenText = '';
    try {
      spokenText = await _voiceService.listen(isArabic: _isArabic);
    } catch (_) {
      spokenText = '';
    } finally {
      if (session == _session) {
        _isListening = false;
        _notify();
      }
    }

    if (session != _session) return '';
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
    final session = _session;

    _isSpeaking = true;
    _speakingMessageId = messageId;
    _notify();

    try {
      await _voiceService.speak(text);
    } catch (_) {
      // Keep the written answer if voice output fails.
    } finally {
      if (session == _session) {
        _isSpeaking = false;
        _speakingMessageId = null;
        _notify();
      }
    }
  }

  /// Clears conversation & temporary session state for student privacy.
  void clearConversation() {
    _session++;
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _voiceService.clearSpeechCache();

    _isLoading = false;
    _isListening = false;
    _isSpeaking = false;
    _speakingMessageId = null;

    _messages.clear();
    _repliesByMessageId.clear();
    _lastReply = null;
    _lastUserText = null;
    _errorMessageId = null;

    _addGreeting();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectivity.dispose();
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _voiceService.clearSpeechCache();
    super.dispose();
  }
}
