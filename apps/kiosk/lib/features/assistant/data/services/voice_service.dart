abstract class VoiceService {
  Future<String> listen({bool isArabic = true});

  Future<void> stopListening();

  /// Prepare speech audio before the student presses Listen.
  Future<void> prepareSpeech(String text);

  Future<void> speak(String text);

  Future<void> stopSpeaking();

  /// Clear cached audio when the conversation ends.
  void clearSpeechCache();
}
