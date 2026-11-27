import 'voice_service.dart';

class MockVoiceService implements VoiceService {
  @override
  Future<String> listen() async {
    // Simulate voice input.
    await Future.delayed(const Duration(seconds: 1));

    return 'This is a simulated voice message.';
  }

  @override
  Future<void> speak(String text) async {
    // Simulate voice output.
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> stopListening() async {}
}
