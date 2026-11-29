import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/assistant_reply.dart';
import '../../models/conversation_turn.dart';
import 'assistant_repository.dart';
import 'mock_assistant_repository.dart';

/// Smart RAG-style repository backed by Groq LLM with verified Delta
/// Technological University (DTU) & UniHub Kiosk knowledge, plus automatic
/// fallback to [MockAssistantRepository] when offline or without an API key.
class GroqRagAssistantRepository implements AssistantRepository {
  GroqRagAssistantRepository({
    AssistantRepository? fallback,
    String? apiKey,
    String? endpoint,
    String? model,
  }) : _fallback = fallback ?? MockAssistantRepository(),
       _apiKey =
           apiKey ??
           const String.fromEnvironment('CHAT_API_KEY', defaultValue: ''),
       _endpoint =
           endpoint ??
           const String.fromEnvironment(
             'CHAT_ENDPOINT',
             defaultValue: 'https://api.groq.com/openai/v1/chat/completions',
           ),
       _model =
           model ??
           const String.fromEnvironment(
             'CHAT_MODEL',
             defaultValue: 'openai/gpt-oss-20b',
           );

  final AssistantRepository _fallback;
  final String _apiKey;
  final String _endpoint;
  final String _model;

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

  @override
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  }) async {
    final fallbackReply = await _fallback.sendMessage(message, history: history);

    if (_apiKey.isEmpty) {
      return fallbackReply;
    }

    final isArabicQuestion = _arabicRegex.hasMatch(message);
    final languageRule = isArabicQuestion
        ? 'CRITICAL: The student asked in Arabic. Reply ONLY in clear natural Arabic. Do NOT use Markdown symbols like * or **.'
        : 'CRITICAL: The student asked in English. Reply ONLY in clear natural English. Do NOT write any Arabic words and do NOT use Markdown symbols like * or **.';

    final recentHistory = history.length > 8
        ? history.sublist(history.length - 8)
        : history;

    final apiMessages = <Map<String, String>>[
      {
        'role': 'system',
        'content': '$_systemPrompt\n\n$languageRule',
      },
      for (final turn in recentHistory)
        {
          'role': turn.role == ConversationRole.user ? 'user' : 'assistant',
          'content': turn.content,
        },
      {'role': 'user', 'content': message},
    ];
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'temperature': 0.3,
              'max_completion_tokens': 350,
              'messages': apiMessages,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint(
          '[GroqRagAssistantRepository] API error (${response.statusCode}): ${response.body}',
        );
        return fallbackReply;
      }

      final decoded = jsonDecode(response.body);
      final choices = decoded['choices'];
      if (choices is List && choices.isNotEmpty) {
        final content = choices[0]['message']?['content']?.toString().trim();
        if (content != null && content.isNotEmpty) {
          return AssistantReply(
            text: content,
            suggestedLocation: fallbackReply.suggestedLocation,
          );
        }
      }
      return fallbackReply;
    } catch (e) {
      debugPrint('[GroqRagAssistantRepository] Fallback used due to: $e');
      return fallbackReply;
    }
  }
}
