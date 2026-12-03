import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../app/navigation/app_routes.dart';
import '../../models/assistant_reply.dart';
import '../../models/conversation_turn.dart';
import 'assistant_repository.dart';
import 'mock_assistant_repository.dart';
import '../../presentation/assistant_feature_flags.dart';

/// UniMind repository backed by the UniHub Backend Proxy with verified Delta
/// Technological University (DTU) & UniHub Kiosk knowledge, plus automatic
/// fallback to [MockAssistantRepository] when the Backend is unavailable.
String _resolveChatEndpoint(String value) {
  final baseUrl = value.trim().replaceFirst(RegExp(r'/+$'), '');
  return baseUrl.endsWith('/ai/chat') ? baseUrl : '$baseUrl/ai/chat';
}

class GroqRagAssistantRepository
    implements
        AssistantRepository,
        CancellableAssistantRepository,
        CloseableAssistantRepository {
  static const String _accessToken = String.fromEnvironment(
    'UNIHUB_ACCESS_TOKEN',
    defaultValue: '',
  );
  GroqRagAssistantRepository({
    AssistantRepository? fallback,
    String? backendUrl,
    http.Client? client,
  }) : _fallback = fallback ?? MockAssistantRepository(),
       _httpClient = client ?? http.Client(),
       _backendUrl = _resolveChatEndpoint(
         backendUrl ??
             const String.fromEnvironment(
               'UNIHUB_BACKEND_URL',
               defaultValue: 'http://localhost:3000',
             ),
       );

  final AssistantRepository _fallback;
  final http.Client _httpClient;
  final String _backendUrl;
  Completer<void>? _activeAbort;
  bool _closed = false;

  @override
  void cancelPendingRequest() {
    final abort = _activeAbort;
    if (abort != null && !abort.isCompleted) {
      abort.complete();
    }
  }

  @override
  void close() {
    if (_closed) return;
    cancelPendingRequest();
    _closed = true;
    _httpClient.close();
  }

  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF]');

  static const String _systemPrompt = '''
You are UniMind AI, the official smart kiosk assistant for Delta Technological University (DTU) in Quesna, Menoufia, Egypt, operating inside the UniHub Smart Kiosk.

Rules:
- Keep answers concise, clear, and easy to read on a kiosk screen or listen to via TTS (usually 2 to 5 short sentences or clean bullet points).
- Do NOT use Markdown formatting symbols like * or ** or #.
- Ground every answer in the verified knowledge base below. NEVER invent room numbers, floor numbers, tuition fees, phone numbers, or schedules that are not in the facts below.

Verified Knowledge Base — Delta Technological University (DTU):
1. Overview & Establishment:
   - Egyptian public technological university established under Law No. 72 of 2019 (قانون إنشاء الجامعات التكنولوجية رقم 72 لسنة 2019).
   - Main campus: Quesna Industrial Zone, Menoufia Governorate, Egypt (المنطقة الصناعية بقويسنا، محافظة المنوفية). Also has a branch in Sadat City (فرع مدينة السادات).
   - Main faculty: Faculty of Industry and Energy Technology (كلية تكنولوجيا الصناعة والطاقة).

2. Study System & Degrees:
   - Credit Hours System (نظام الساعات المعتمدة) across two semesters per year, heavily focused on hands-on labs, workshops, and mandatory field training in nearby factories.
   - 4-year (2+2) path: Higher Professional Diploma in Technology (الدبلوم المهني العالي في التكنولوجيا) after 2 years, and Bachelor of Technology (البكالوريوس المهني في التكنولوجيا) after 4 years, with pathways to professional Master's and PhD degrees.

3. Admission & Coordination:
   - Accepts Technical Diploma graduates (3-year & 5-year) and technical institute graduates (80% of seats) as well as Thanaweya Amma students (20%) through the Egyptian national coordination portal (موقع التنسيق الحكومي).

4. Academic Programs & Published Labs:
   - Mechatronics Technology (تكنولوجيا الميكاترونكس — مقر قويسنا): mechanical, electrical, electronic, and control systems. Paths: Industrial Processes & Control, Control & Automation. Labs: CNC Machining Workshop, Pneumatics & Hydraulics Lab, Robotics Systems Lab, Industrial Process Control Lab, Automatic Control Lab, PLC Lab, Computer Applications 2 / Embedded Systems Lab, Mechatronics Systems Lab.
   - Autotronics Technology (تكنولوجيا الأوتوترونكس — مقر قويسنا): modern automotive mechanics, electrical, and electronic systems. Labs: Vehicle Models Lab (brakes, ABS, electric steering, suspension), Automatic Transmission Lab (CVT & DCT), Ignition & Hybrid Labs.
   - New & Renewable Energy Technology (تكنولوجيا الطاقة الجديدة والمتجددة — مقر قويسنا): solar PV & thermal, wind, hybrid, hydropower, bioenergy, green hydrogen, fuel cells. Facilities: Basic Renewable Energy Lab, Renewable Energy Systems Lab (energy storage), Electrical/Electronic/Digital Circuits Lab, and a 45 kW Solar Pumping Station.
   - Refrigeration & Air Conditioning Technology (تكنولوجيا التبريد والتكييف — مقر قويسنا).
   - Prosthetics & Orthotics Technology (تكنولوجيا الأطراف الصناعية والأجهزة التقويمية — مقر قويسنا): prosthetics, orthotics, biomechanics, rehabilitation.
   - Information Technology (تكنولوجيا المعلومات): offered at the Sadat City branch (فرع مدينة السادات), not Quesna campus.

5. Campus Offices:
   - Training and Services Office (مكتب التدريب والخدمات): located in the University Administration Building, next to the University Career Development Center (مبنى إدارة الجامعة بجوار المركز الجامعي للتطوير المهني).
   - Student Affairs (شؤون الطلاب): handles registration, enrollment inquiries, and student records. (Exact indoor room numbers are not yet in the kiosk database.)

6. UniHub Smart Kiosk Services:
   - PDF Printing (طباعة ملفات PDF): Upload PDF in Student App -> receive Print Code / QR -> open "PDF Printing" on the kiosk -> scan QR or enter code -> preview & confirm print.
   - Official Documents (المستندات الرسمية — إثبات قيد، بيان درجات، خطة كورس): Select "Official Documents" from Main Menu -> choose document type -> review fee & confirm payment from Student Wallet -> prints with watermark and instant QR verification code.
   - Document Verification (صفحة التحقق): Anyone can scan the QR code on an official document (or enter the verification code manually) to verify its authenticity live against the university database.
   - Digital Queue (حجز دور في الطابور الرقمي E-Ticket): Book a ticket from Main Menu or Student App for Student Affairs / offices and receive a mobile push notification when called.
   - Feedback & Privacy: Students can rate the service at the end; ending the session or walking away automatically clears all temporary chat data.
''';

  String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  AssistantReply? _detectClarification(
    String message, {
    required bool isArabic,
    required List<ConversationTurn> history,
  }) {
    final norm = _normalize(message);

    final mentionsLab =
        norm.contains('معمل') ||
        norm.contains('معامل') ||
        norm.contains('لاب') ||
        RegExp(r'\blabs?\b').hasMatch(norm);

    final namesProgram =
        norm.contains('ميكاترونكس') ||
        norm.contains('mechatronics') ||
        norm.contains('اوتوترونكس') ||
        norm.contains('autotronics') ||
        norm.contains('طاقه') ||
        norm.contains('renewable') ||
        norm.contains('تبريد') ||
        norm.contains('refrigeration') ||
        norm.contains('اطراف') ||
        norm.contains('prosthetics') ||
        norm.contains('معلومات') ||
        norm.contains('information technology') ||
        norm.contains('cnc') ||
        norm.contains('plc') ||
        norm.contains('روبوت');

    final isFollowUpPronoun =
        history.isNotEmpty &&
        (norm.contains('معاملها') ||
            norm.contains('معامله') ||
            norm.contains('بتاعته') ||
            norm.contains('بتاعتها') ||
            norm.contains('فيه') ||
            norm.contains('فيها') ||
            RegExp(r'\b(it|its|they|their|them)\b').hasMatch(norm));

    if (mentionsLab && !namesProgram && !isFollowUpPronoun) {
      return AssistantReply(
        text: isArabic
            ? 'تقصد معامل أي برنامج في جامعة الدلتا التكنولوجية؟ اختار البرنامج المطلوب:'
            : 'Which program labs at Delta Technological University are you asking about? Choose an option:',
        clarificationOptions: isArabic
            ? const [
                'ما هي معامل برنامج الميكاترونكس؟',
                'ما هي معامل برنامج الأوتوترونكس؟',
                'ما هي معامل الطاقة الجديدة والمتجددة؟',
                'أين يوجد برنامج تكنولوجيا المعلومات؟',
              ]
            : const [
                'What labs are in the Mechatronics program?',
                'What labs are in the Autotronics program?',
                'What labs are in Renewable Energy?',
                'Where is the Information Technology program?',
              ],
      );
    }

    final asksGeneralService =
        (norm.contains('خدمه') ||
            norm.contains('خدمات') ||
            norm.contains('كيوسك') ||
            norm.contains('service')) &&
        !norm.contains('تدريب') &&
        !norm.contains('training') &&
        !norm.contains('طباعه') &&
        !norm.contains('اطبع') &&
        !norm.contains('print') &&
        !norm.contains('pdf') &&
        !norm.contains('قيد') &&
        !norm.contains('درجات') &&
        !norm.contains('مستند') &&
        !norm.contains('document') &&
        !norm.contains('طابور') &&
        !norm.contains('تذكره') &&
        !norm.contains('ticket') &&
        !norm.contains('queue');

    if (asksGeneralService) {
      return AssistantReply(
        text: isArabic
            ? 'أقدر أساعدك في خدمات الكيوسك التالية، اختار الخدمة اللي محتاجها:'
            : 'I can help you with these UniHub Kiosk services. Which one do you need?',
        clarificationOptions: isArabic
            ? const [
                'إزاي أطبع ملف PDF من الكيوسك؟',
                'إزاي أطلب شهادة قيد أو مستند رسمي؟',
                'إزاي أحجز تذكرة طابور E-Ticket؟',
                'أين يوجد مكتب التدريب والخدمات؟',
              ]
            : const [
                'How do I print a PDF from the kiosk?',
                'How do I request an official document?',
                'How do I book a digital queue E-Ticket?',
                'Where is the Training and Services Office?',
              ],
      );
    }

    return null;
  }

  AssistantAction? _detectSuggestedAction(String message) {
    final norm = _normalize(message);

    if (norm.contains('طباعه') ||
        norm.contains('اطبع') ||
        norm.contains('pdf') ||
        norm.contains('print')) {
      return const AssistantAction(
        labelAr: 'افتح خدمة طباعة PDF الآن',
        labelEn: 'Open PDF Printing',
        routeName: AppRoutes.printing,
      );
    }

    if (norm.contains('شهاده قيد') ||
        norm.contains('اثبات قيد') ||
        norm.contains('بيان درجات') ||
        norm.contains('مستند') ||
        norm.contains('ورق رسمي') ||
        norm.contains('official document') ||
        norm.contains('transcript') ||
        norm.contains('enrollment')) {
      return const AssistantAction(
        labelAr: 'افتح طلب المستندات الرسمية',
        labelEn: 'Open Official Documents',
        routeName: AppRoutes.documents,
      );
    }

    return null;
  }

  AssistantReply _withSuggestedAction(
    AssistantReply reply,
    AssistantAction? action,
  ) {
    return AssistantReply(
      text: reply.text,
      suggestedLocation: reply.suggestedLocation,
      clarificationOptions: reply.clarificationOptions,
      suggestedAction: action ?? reply.suggestedAction,
      suggestions: reply.suggestions,
      sources: reply.sources,
      status: reply.status,
      actions: reply.actions,
      steps: reply.steps,
      locationId: reply.locationId,
    );
  }

  @override
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  }) async {
    final messageIsArabic = _arabicRegex.hasMatch(message);

    final clarification = _detectClarification(
      message,
      isArabic: messageIsArabic,
      history: history,
    );
    if (clarification != null) return clarification;

    final suggestedAction = _detectSuggestedAction(message);
    if (_closed) {
      final fallback = await _fallback.sendMessage(message, history: history);
      return _withSuggestedAction(fallback, suggestedAction);
    }

    // Create the abort handle before awaiting the Mock fallback so Stop can
    // cancel the whole operation, not only the later HTTP portion.
    final abort = Completer<void>();
    _activeAbort = abort;
    AssistantReply? fallbackReply;

    try {
      final localFallback = await _fallback.sendMessage(
        message,
        history: history,
      );
      fallbackReply = localFallback;
      if (abort.isCompleted) {
        throw http.RequestAbortedException(Uri.parse(_backendUrl));
      }

      final languageRule = messageIsArabic
          ? 'CRITICAL: The student asked in Arabic. Reply ONLY in clear natural Arabic. Do NOT use Markdown symbols like * or **.'
          : 'CRITICAL: The student asked in English. Reply ONLY in clear natural English. Do NOT write any Arabic words and do NOT use Markdown symbols like * or **.';

      final recentHistory = history.length > 8
          ? history.sublist(history.length - 8)
          : history;

      final apiMessages = <Map<String, String>>[
        {'role': 'system', 'content': '$_systemPrompt\n\n$languageRule'},
        for (final turn in recentHistory)
          {
            'role': turn.role == ConversationRole.user ? 'user' : 'assistant',
            'content': turn.content,
          },
        {'role': 'user', 'content': message},
      ];

      final request =
          http.AbortableRequest(
              'POST',
              Uri.parse(_backendUrl),
              abortTrigger: abort.future,
            )
            ..headers.addAll({
              'Content-Type': 'application/json',
              if (_accessToken.isNotEmpty)
                'Authorization': 'Bearer $_accessToken',
            })
            ..body = jsonEncode({'messages': apiMessages});

      final streamedResponse = await _httpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint(
          '[UniMind Backend] HTTP ${response.statusCode}; using mock fallback.',
        );
        return _withSuggestedAction(localFallback, suggestedAction);
      }

      final decoded = jsonDecode(response.body);
      final data = decoded is Map ? decoded['data'] : null;
      if (data is Map) {
        final metadataEnabled = AssistantFeatureFlags.structuredReplyMetadata;
        final structured = metadataEnabled
            ? AssistantReply.fromJson(
                Map<String, dynamic>.from(data),
                suggestedLocation: localFallback.suggestedLocation,
                clarificationOptions: localFallback.clarificationOptions,
                suggestedAction:
                    suggestedAction ?? localFallback.suggestedAction,
              )
            : AssistantReply(
                text: data['reply']?.toString() ?? '',
                suggestedLocation: localFallback.suggestedLocation,
                clarificationOptions: localFallback.clarificationOptions,
                suggestedAction:
                    suggestedAction ?? localFallback.suggestedAction,
              );

        if (structured.text.trim().isNotEmpty) {
          return structured;
        }
      }

      return _withSuggestedAction(localFallback, suggestedAction);
    } on http.RequestAbortedException {
      rethrow;
    } on TimeoutException {
      cancelPendingRequest();
      debugPrint('[UniMind Backend] Request timed out; using mock fallback.');
      final fallback =
          fallbackReply ??
          await _fallback.sendMessage(message, history: history);
      return _withSuggestedAction(fallback, suggestedAction);
    } catch (e) {
      debugPrint('[GroqRagAssistantRepository] Fallback used due to: $e');
      final fallback =
          fallbackReply ??
          await _fallback.sendMessage(message, history: history);
      return _withSuggestedAction(fallback, suggestedAction);
    } finally {
      if (identical(_activeAbort, abort)) {
        _activeAbort = null;
      }
    }
  }
}
