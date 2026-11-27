import 'dart:async';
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
    this.maxRecordDuration = const Duration(seconds: 15),
    this.silenceDuration = const Duration(milliseconds: 2000),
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
             defaultValue: 'whisper-large-v3',
           );

  final String _sttEndpoint;
  final String _sttApiKey;
  final String _sttModel;
  final String? languageCode;
  final Duration maxRecordDuration;
  final Duration silenceDuration;
  final double silenceThresholdDb;

  final AudioPlayer _player = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();

  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF]');

  static const String _arabicPrompt =
      'جامعة الدلتا التكنولوجية، فرع قويسنا، فرع مدينة السادات، كلية تكنولوجيا الصناعة والطاقة، '
      'برنامج الميكاترونكس، الأوتوترونكس، الطاقة الجديدة والمتجددة، التبريد والتكييف، '
      'الأطراف الصناعية والأجهزة التقويمية، تكنولوجيا المعلومات، مكتب التدريب والخدمات، '
      'المركز الجامعي للتطوير المهني، شهادة قيد، طباعة PDF، نظام 2+2، UniMind، UniHub.';

  static const String _englishPrompt =
      'Delta Technological University (DTU), Quesna campus, Sadat City campus, '
      'Faculty of Industry and Energy Technology, Mechatronics, Autotronics, '
      'New and Renewable Energy, Refrigeration and Air Conditioning, '
      'Prosthetics and Orthotics, Information Technology, Training and Services Office, '
      'PDF printing, official documents, 2+2 study system, UniMind, UniHub.';

  static const List<String> _hallucinations = [
    'شكرا للمشاهدة',
    'شكراً للمشاهدة',
    'اشترك في القناة',
    'لا تنسوا الاشتراك',
    'ترجمة نانسي',
    'thank you for watching',
    'thanks for watching',
    'subtitles by',
  ];

  bool _manualStopRequested = false;
  int _speakGeneration = 0;
  Completer<void>? _speakCompleter;

  @override
  Future<void> stopListening() async {
    _manualStopRequested = true;
  }

  @override
  Future<void> stopSpeaking() async {
    _speakGeneration++;
    try {
      await _player.stop();
    } catch (_) {}
    final completer = _speakCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
    _speakCompleter = null;
  }

  @override
  Future<String> listen({bool isArabic = true}) async {
    await stopSpeaking();
    _manualStopRequested = false;

    final tempFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'unimind_stt_${DateTime.now().microsecondsSinceEpoch}.wav',
    );

    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          autoGain: true,
          echoCancel: true,
          noiseSuppress: true,
        ),
        path: tempFile.path,
      );

      final shouldTranscribe = await _waitForSpeechOrStop();
      final recordedPath = await _recorder.stop();

      if (!shouldTranscribe) {
        debugPrint('[WindowsTtsVoiceService] No speech detected.');
        return '';
      }

      final audioFile = recordedPath != null ? File(recordedPath) : tempFile;
      if (!await audioFile.exists() || await audioFile.length() < 4000) {
        return '';
      }

      if (_sttApiKey.isEmpty && _sttEndpoint.contains('api.groq.com')) {
        debugPrint('[WindowsTtsVoiceService] Missing STT_API_KEY.');
        return '';
      }

      final text = await _transcribeAudio(audioFile, isArabic: isArabic);
      return _cleanTranscription(text);
    } catch (e) {
      debugPrint('[WindowsTtsVoiceService] STT error: $e');
      try {
        if (await _recorder.isRecording()) {
          await _recorder.stop();
        }
      } catch (_) {}
      return '';
    } finally {
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    }
  }

  Future<bool> _waitForSpeechOrStop() async {
    const pollInterval = Duration(milliseconds: 120);
    final stopwatch = Stopwatch()..start();
    DateTime? silenceStartedAt;
    bool detectedSpeech = false;

    while (stopwatch.elapsed < maxRecordDuration) {
      await Future<void>.delayed(pollInterval);
      if (_manualStopRequested) break;
      if (!await _recorder.isRecording()) break;

      final amp = await _recorder.getAmplitude();
      final isSpeakingNow = amp.current > silenceThresholdDb;

      if (isSpeakingNow) {
        detectedSpeech = true;
        silenceStartedAt = null;
      } else if (detectedSpeech) {
        silenceStartedAt ??= DateTime.now();
        if (DateTime.now().difference(silenceStartedAt) >= silenceDuration) {
          break;
        }
      }
    }

    return detectedSpeech || _manualStopRequested;
  }

  Future<String> _transcribeAudio(
    File audioFile, {
    required bool isArabic,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(_sttEndpoint));

    if (_sttApiKey.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $_sttApiKey';
    }
    if (_sttModel.isNotEmpty) {
      request.fields['model'] = _sttModel;
    }

    final lang = (languageCode != null && languageCode!.isNotEmpty)
        ? languageCode!
        : (isArabic ? 'ar' : 'en');
    request.fields['language'] = lang;
    request.fields['prompt'] = isArabic ? _arabicPrompt : _englishPrompt;
    request.fields['temperature'] = '0';

    request.files.add(
      await http.MultipartFile.fromPath('file', audioFile.path),
    );

    final streamed = await request.send().timeout(const Duration(seconds: 25));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      debugPrint(
        '[WindowsTtsVoiceService] STT HTTP ${streamed.statusCode}: $body',
      );
      return '';
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      return (decoded['text'] as String? ?? '').trim();
    }
    return '';
  }

  String _cleanTranscription(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final lower = trimmed.toLowerCase();
    for (final phrase in _hallucinations) {
      if (lower == phrase || (lower.contains(phrase) && trimmed.length < 35)) {
        return '';
      }
    }
    return trimmed;
  }

  @override
  Future<void> speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    await stopSpeaking();
    final generation = ++_speakGeneration;

    final voice = _arabicRegex.hasMatch(clean)
        ? 'ar-EG-SalmaNeural'
        : 'en-US-AriaNeural';

    final tempFile = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'unimind_tts_${DateTime.now().microsecondsSinceEpoch}.mp3',
    );

    StreamSubscription<void>? completeSub;
    try {
      final tts = FlutterEdgeTts(voice: voice);
      final result = await tts.synthesize(clean);
      if (generation != _speakGeneration) return;

      await tempFile.writeAsBytes(result.audioBytes, flush: true);
      if (generation != _speakGeneration) return;

      final completer = Completer<void>();
      _speakCompleter = completer;
      completeSub = _player.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });

      await _player.play(DeviceFileSource(tempFile.path));
      await completer.future;
    } finally {
      await completeSub?.cancel();
      if (_speakCompleter != null &&
          !_speakCompleter!.isCompleted &&
          generation == _speakGeneration) {
        _speakCompleter!.complete();
        _speakCompleter = null;
      }
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    }
  }

  Future<void> dispose() async {
    await stopSpeaking();
    await stopListening();
    await _player.dispose();
    await _recorder.dispose();
  }
}