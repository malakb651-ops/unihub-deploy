import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_tts/flutter_edge_tts.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';

import 'voice_service.dart';

String _defaultTranscriptionEndpoint() {
  const backendUrl = String.fromEnvironment(
    'UNIHUB_BACKEND_URL',
    defaultValue: 'http://localhost:3000',
  );

  final baseUrl = backendUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  return baseUrl.endsWith('/ai/transcribe')
      ? baseUrl
      : '$baseUrl/ai/transcribe';
}

class WindowsTtsVoiceService implements VoiceService {
  static const String _accessToken = String.fromEnvironment(
    'UNIHUB_ACCESS_TOKEN',
    defaultValue: '',
  );
  WindowsTtsVoiceService({
    String? sttEndpoint,
    String? sttModel,
    this.languageCode,
    this.maxRecordDuration = const Duration(seconds: 15),
    this.silenceDuration = const Duration(milliseconds: 2000),
    this.silenceThresholdDb = -38.0,
  }) : _sttEndpoint = sttEndpoint ?? _defaultTranscriptionEndpoint(),
       _sttModel =
           sttModel ??
           const String.fromEnvironment(
             'STT_MODEL',
             defaultValue: 'whisper-large-v3',
           );

  final String _sttEndpoint;
  final String _sttModel;
  final String? languageCode;
  final Duration maxRecordDuration;
  final Duration silenceDuration;
  final double silenceThresholdDb;

  final AudioPlayer _player = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();

  // Recent prepared audio, kept in memory for fast playback.
  final Map<String, Uint8List> _speechCache = {};
  final Map<String, Future<Uint8List?>> _speechPreparations = {};

  int _cacheGeneration = 0;
  static const int _maxCachedSpeechItems = 8;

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
    if (_accessToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $_accessToken';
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
    if (decoded is Map) {
      final data = decoded['data'];
      final transcription = data is Map ? data['text'] : decoded['text'];
      return transcription?.toString().trim() ?? '';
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

  String _voiceFor(String text) {
    return _arabicRegex.hasMatch(text)
        ? 'ar-EG-SalmaNeural'
        : 'en-US-AriaNeural';
  }

  String _speechCacheKey(String text) {
    return '${_voiceFor(text)}::$text';
  }

  Future<Uint8List?> _getOrPrepareSpeech(String text) {
    final key = _speechCacheKey(text);

    // Move a cache hit to the newest position.
    final cached = _speechCache.remove(key);
    if (cached != null) {
      _speechCache[key] = cached;
      return Future<Uint8List?>.value(cached);
    }

    // Reuse an existing preparation request.
    final existing = _speechPreparations[key];
    if (existing != null) return existing;

    final generation = _cacheGeneration;

    late final Future<Uint8List?> preparation;

    preparation =
        (() async {
          final tts = FlutterEdgeTts(
            voice: _voiceFor(text),
            outputFormat: EdgeTtsOutputFormat.audio24Khz96KbitrateMonoMp3,
          );

          try {
            final result = await tts.synthesize(text);

            // Do not cache audio from a conversation that has been cleared.
            if (generation != _cacheGeneration) return null;

            final bytes = result.audioBytes;
            _speechCache[key] = bytes;

            while (_speechCache.length > _maxCachedSpeechItems) {
              _speechCache.remove(_speechCache.keys.first);
            }

            return bytes;
          } finally {
            try {
              await tts.close();
            } catch (_) {
              // Do not hide the synthesis result because cleanup failed.
            }
          }
        })().whenComplete(() {
          if (identical(_speechPreparations[key], preparation)) {
            _speechPreparations.remove(key);
          }
        });

    _speechPreparations[key] = preparation;
    return preparation;
  }

  @override
  Future<void> prepareSpeech(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    try {
      await _getOrPrepareSpeech(clean);
    } catch (e) {
      debugPrint('[WindowsTtsVoiceService] Speech preparation failed: $e');
    }
  }

  @override
  void clearSpeechCache() {
    _cacheGeneration++;
    _speechCache.clear();
    _speechPreparations.clear();
  }

  @override
  Future<void> speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    await stopSpeaking();
    final generation = ++_speakGeneration;

    final audioBytes = await _getOrPrepareSpeech(clean);

    if (generation != _speakGeneration || audioBytes == null) {
      return;
    }

    final completer = Completer<void>();
    _speakCompleter = completer;

    StreamSubscription<void>? completeSub;

    try {
      completeSub = _player.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });

      // Play the prepared MP3 directly from memory.
      await _player.play(BytesSource(audioBytes, mimeType: 'audio/mpeg'));

      if (generation != _speakGeneration) return;

      await completer.future;
    } finally {
      await completeSub?.cancel();

      if (identical(_speakCompleter, completer)) {
        if (!completer.isCompleted) {
          completer.complete();
        }
        _speakCompleter = null;
      }
    }
  }

  Future<void> dispose() async {
    clearSpeechCache();
    await stopSpeaking();
    await stopListening();
    await _player.dispose();
    await _recorder.dispose();
  }
}
