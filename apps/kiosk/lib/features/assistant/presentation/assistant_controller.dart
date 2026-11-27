// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';

import '../data/repositories/assistant_repository.dart';
import '../data/services/voice_service.dart';
import '../models/assistant_reply.dart';
import '../models/chat_message.dart';
import 'assistant_strings.dart';

/// What the assistant is doing right now. Drives the header status pill.
enum AssistantStatus { ready, listening, thinking, speaking }

class AssistantController extends ChangeNotifier {
  final AssistantRepository _repository;
  final VoiceService _voiceService;

  AssistantController({
    required AssistantRepository repository,
    required VoiceService voiceService,
    bool initialIsArabic = true,
  }) : _repository = repository,
       _voiceService = voiceService,
       _isArabic = initialIsArabic {
    _addGreeting();
  }

  final List<ChatMessage> _messages = [];

  bool _isArabic;
  bool _isLoading = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _disposed = false;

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
  AssistantReply? get lastReply => _lastReply;
  String? get errorMessageId => _errorMessageId;

  bool get canRetry =>
      _errorMessageId != null && _lastUserText != null && !_isLoading;

  AssistantStatus get status {
    if (_isListening) return AssistantStatus.listening;
    if (_isLoading) return AssistantStatus.thinking;
    if (_isSpeaking) return AssistantStatus.speaking;
    return AssistantStatus.ready;
  }

  void toggleLanguage() {
    _isArabic = !_isArabic;
    clearConversation();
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

  Future<void> sendTextMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    final session = _session;
    _lastUserText = trimmed;
    _errorMessageId = null;

    _addMessage(text: trimmed, sender: MessageSender.user);

    _isLoading = true;
    _notify();

    try {
      final reply = await _repository.sendMessage(trimmed);
      if (session != _session) return;

      _lastReply = reply;
      _addMessage(text: reply.text, sender: MessageSender.assistant);
    } catch (_) {
      if (session != _session) return;

      final failure = AssistantReply(text: strings.failureText);
      _lastReply = failure;

      _errorMessageId = _addMessage(
        text: failure.text,
        sender: MessageSender.assistant,
      ).id;
    } finally {
      // Do not let an old request change the new conversation state.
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

  Future<void> sendVoiceMessage() async {
    if (_isListening || _isLoading || _isSpeaking) return;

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

    if (session != _session || spokenText.trim().isEmpty) return;

    await sendTextMessage(spokenText);

    final reply = _lastReply;
    if (session != _session || reply == null || _errorMessageId != null) return;

    await _speak(reply.text);
  }

  Future<void> stopVoiceListening() async {
    if (!_isListening) return;
    await _voiceService.stopListening();
  }

  Future<void> speakMessage(ChatMessage message) async {
    if (_isListening || _isLoading || _isSpeaking) return;
    await _speak(message.text);
  }

  Future<void> _speak(String text) async {
    final session = _session;

    _isSpeaking = true;
    _notify();

    try {
      await _voiceService.speak(text);
    } catch (_) {
      // Keep the written answer if voice output fails.
    } finally {
      if (session == _session) {
        _isSpeaking = false;
        _notify();
      }
    }
  }

  void clearConversation() {
    _session++;
    _voiceService.stopSpeaking();
    _voiceService.stopListening();

    _isLoading = false;
    _isListening = false;
    _isSpeaking = false;

    _messages.clear();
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
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    super.dispose();
  }
}
