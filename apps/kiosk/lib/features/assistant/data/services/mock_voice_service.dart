import 'voice_service.dart';

class MockVoiceService implements VoiceService {
  @override
  Future<String> listen({bool isArabic = true}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return isArabic
        ? 'أين يوجد مكتب التدريب والخدمات؟'
        : 'Where is the Training and Services Office?';
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> prepareSpeech(String text) async {}

  @override
  void clearSpeechCache() {}

  @override
  Future<void> speak(String text) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> stopSpeaking() async {}
}
