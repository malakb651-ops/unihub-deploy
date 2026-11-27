abstract class VoiceService {
  Future<String> listen();
  Future<void> stopListening();
  Future<void> speak(String text);
}
