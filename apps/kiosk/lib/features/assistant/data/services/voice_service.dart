abstract class VoiceService {
  Future<String> listen({bool isArabic = true});
  Future<void> stopListening();
  Future<void> speak(String text);
  Future<void> stopSpeaking();
}