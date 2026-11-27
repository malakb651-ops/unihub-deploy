import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_tts/flutter_edge_tts.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';

import 'voice_service.dart';

class WindowsTtsVoiceService implements VoiceService {
  WindowsTtsVoiceService({
    String? sttEndpoint,
    String? sttApiKey,
    String? sttModel,
    this.languageCode,
    this.maxListenDuration = const Duration(seconds: 15),
    this.silenceStopDuration = const Duration(milliseconds: 2000),
    this.silenceThresholdDb = -38.0,
  }) : _sttEndpoint =
           sttEndpoint ??
           const String.fromEnvironment(
             'STT_ENDPOINT',
             defaultValue:
                 'https://api.groq.com/openai/v1/audio/transcriptions',
           ),
       _sttApiKey =
           sttApiKey ??
           const String.fromEnvironment('STT_API_KEY', defaultValue: ''),
       _sttModel =
           sttModel ??
           const String.fromEnvironment(
             'STT_MODEL',
             defaultValue: 'whisper-large-v3-turbo',
           );

  final String _sttEndpoint;
  final String _sttApiKey;
  final String _sttModel;
  final String? languageCode;
  final Duration maxListenDuration;
  final Duration silenceStopDuration;
  final double silenceThresholdDb;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _manualStopRequested = false;
  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF]');

  @override
  Future<void> stopListening() async {
    _manualStopRequested = true;
  }

  @override
  Future<String> listen() async {
    _manualStopRequested = false;
    final tempFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'unimind_stt_${DateTime.now().millisecondsSinceEpoch}.wav',
    );

    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: tempFile.path,
      );

      final shouldTranscribe = await _waitForSpeechOrStop();
      final recordedPath = await _recorder.stop();

      if (!shouldTranscribe) {
        debugPrint('[WindowsTtsVoiceService] No speech detected.');
        return '';
      }

      if (recordedPath == null || recordedPath.isEmpty) return '';

      final audioFile = File(recordedPath);
      if (!await audioFile.exists() || await audioFile.length() < 2000) {
        debugPrint('[WindowsTtsVoiceService] Recorded audio is too short.');
        return '';
      }

      if (_sttEndpoint.isEmpty) {
        debugPrint('[WindowsTtsVoiceService] STT_ENDPOINT is empty.');
        return '';
      }

      return await _transcribeAudio(audioFile);
    } catch (e) {
      debugPrint('[WindowsTtsVoiceService] Mic recording failed: $e');
      return '';
    } finally {
      _manualStopRequested = false;
      try {
        if (await _recorder.isRecording()) {
          await _recorder.stop();
        }
      } catch (_) {}

      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<bool> _waitForSpeechOrStop() async {
    const pollInterval = Duration(milliseconds: 120);
    final stopwatch = Stopwatch()..start();
    DateTime? silenceStartedAt;
    bool heardSpeech = false;

    while (stopwatch.elapsed < maxListenDuration && !_manualStopRequested) {
      await Future<void>.delayed(pollInterval);
      if (_manualStopRequested) break;
      if (!await _recorder.isRecording()) break;

      final amp = await _recorder.getAmplitude();
      final isSpeakingNow = amp.current > silenceThresholdDb;

      if (isSpeakingNow) {
        heardSpeech = true;
        silenceStartedAt = null;
      } else if (heardSpeech) {
        silenceStartedAt ??= DateTime.now();
        if (DateTime.now().difference(silenceStartedAt) >=
            silenceStopDuration) {
          break;
        }
      }
    }

    return heardSpeech || _manualStopRequested;
  }

  Future<String> _transcribeAudio(File audioFile) async {
    final request = http.MultipartRequest('POST', Uri.parse(_sttEndpoint));

    if (_sttApiKey.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $_sttApiKey';
    }
    if (_sttModel.isNotEmpty) {
      request.fields['model'] = _sttModel;
    }
    if (languageCode != null && languageCode!.isNotEmpty) {
      request.fields['language'] = languageCode!;
    }
    request.files.add(
      await http.MultipartFile.fromPath('file', audioFile.path),
    );

    final streamed = await request.send().timeout(const Duration(seconds: 20));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      debugPrint(
        '[WindowsTtsVoiceService] STT error (${streamed.statusCode}): $body',
      );
      return '';
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      final text = (decoded['text'] ?? decoded['transcript'] ?? '')
          .toString()
          .trim();
      debugPrint('[WindowsTtsVoiceService] Transcript: $text');
      return text;
    }
    return '';
  }

  @override
  Future<void> speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final isArabic = _arabicRegex.hasMatch(clean);
    final voice = isArabic ? 'ar-EG-SalmaNeural' : 'en-US-AriaNeural';

    final tts = FlutterEdgeTts(voice: voice);
    final result = await tts.synthesize(clean);

    if (result.audioBytes.isEmpty) {
      debugPrint('[WindowsTtsVoiceService] No audio bytes synthesized.');
      return;
    }

    final tempFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'unimind_tts_${DateTime.now().millisecondsSinceEpoch}.mp3',
    );

    try {
      await tempFile.writeAsBytes(result.audioBytes, flush: true);
      await _player.stop();

      final completed = _player.onPlayerComplete.first;
      await _player.play(DeviceFileSource(tempFile.path));
      await completed;
    } finally {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }
}
