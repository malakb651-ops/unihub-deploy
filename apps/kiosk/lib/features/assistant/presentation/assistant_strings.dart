/// Bilingual (Arabic / English) UI strings for the UniMind AI Kiosk screen.
class AssistantStrings {
  final bool isArabic;

  const AssistantStrings({required this.isArabic});

  String get appTitle => 'UniMind AI';
  String get appSubtitle =>
      isArabic ? 'مساعدك الذكي داخل الجامعة' : 'Your smart campus assistant';

  String get greeting => isArabic
      ? 'أهلاً بك في UniMind AI! اسألني عن أماكن القاعات والمعامل أو الخدمات الجامعية.'
      : "Hi, I'm UniMind. Ask me where something is on campus or how to use a service.";

  String get failureText => isArabic
      ? 'تعذر الحصول على رد من UniMind حالياً. يرجى التحقق من الاتصال والمحاولة مرة أخرى.'
      : "UniMind can't answer right now. Check the connection and try again.";

  String get generationStoppedText => isArabic
      ? 'تم إيقاف توليد الرد. يمكنك إعادة المحاولة.'
      : 'Response generation was stopped. You can try again.';

  String get stopGenerationTooltip =>
      isArabic ? 'إيقاف توليد الرد' : 'Stop response generation';

  String get statusReady => isArabic ? 'جاهز للمساعدة' : 'Ready';
  String get statusListening => isArabic ? 'جاري الاستماع...' : 'Listening';
  String get statusThinking => isArabic ? 'جاري التفكير...' : 'Thinking';
  String get statusSpeaking => isArabic ? 'جاري التحدث...' : 'Speaking';

  String get newChat => isArabic ? 'محادثة جديدة' : 'New chat';
  String get backToMenu => isArabic ? 'القائمة الرئيسية' : 'Main menu';
  String get endSession => isArabic ? 'إنهاء الجلسة' : 'End session';
  String get languageToggle => isArabic ? 'EN' : 'عربي';

  String get newChatDialogTitle =>
      isArabic ? 'بدء محادثة جديدة؟' : 'Start a new chat?';
  String get newChatDialogContent => isArabic
      ? 'سيتم مسح المحادثة الحالية والبدء من جديد.'
      : 'This clears the current conversation.';
  String get keepChat => isArabic ? 'إبقاء المحادثة' : 'Keep chat';
  String get confirmNewChat => isArabic ? 'محادثة جديدة' : 'Start new chat';

  String get welcomeTitle => isArabic
      ? 'كيف يمكنني مساعدتك داخل الحرم الجامعي؟'
      : 'What do you need on campus?';
  String get welcomeSubtitle => isArabic
      ? 'اسأل عن معمل أو مدرج أو خدمة طلابية. يمكنك التحدث صوتياً أو الكتابة أو اختيار سؤال جاهز.'
      : 'Ask about a lab, a hall or a service. Speak, type, or tap a question below.';
  String get quickPromptsTitle =>
      isArabic ? 'اختر سؤالاً جاهزاً للبدء' : 'Tap a question to start';

  List<String> get quickPrompts => isArabic
      ? const [
          'ما هي معامل برنامج الميكاترونكس؟',
          'أين يوجد مكتب التدريب والخدمات؟',
          'ما هي البرامج المتاحة في مقر قويسنا؟',
          'كيف أستخرج إثبات قيد من الكيوسك؟',
        ]
      : const [
          'What labs are in the Mechatronics program?',
          'Where is the Training and Services Office?',
          'What programs are offered at Quesna campus?',
          'How do I print an official enrollment letter?',
        ];

  String get inputHint => isArabic
      ? 'اسأل UniMind AI عن أي شيء...'
      : 'Ask about a lab, a hall or a service';
  String get listeningCaption => isArabic
      ? 'جاري الاستماع... تحدث بسؤالك الآن.'
      : 'Listening. Speak your question.';
  String get sendTooltip => isArabic ? 'إرسال' : 'Send message';
  String get micTooltipListening => isArabic ? 'جاري الاستماع' : 'Listening';
  String get micTooltipIdle => isArabic ? 'تحدث بسؤالك' : 'Speak your question';

  String get listenAction => isArabic ? 'استماع للرد' : 'Listen';
  String get retryAction => isArabic ? 'إعادة المحاولة' : 'Try again';
  String onTheMapLabel(String place) =>
      isArabic ? 'على الخريطة: $place' : 'On the map: $place';

  String get mapTitle => isArabic ? 'خريطة الحرم الجامعي' : 'Campus map';
  String get mapSubtitle =>
      isArabic ? 'جامعة الدلتا التكنولوجية' : 'Delta Technological University';
  String get campusDefaultPin => isArabic ? 'الحرم الجامعي' : 'Campus';
  String get mapEmptyHint => isArabic
      ? 'يظهر هنا موقع الحرم الجامعي. اسأل UniMind AI عن المباني والمعامل وسيتم تحديدها هنا.'
      : 'Ask UniMind about a place and it will be marked here.';
  String get zoomIn => isArabic ? 'تكبير' : 'Zoom in';
  String get zoomOut => isArabic ? 'تصغير' : 'Zoom out';
  String get recenterMap =>
      isArabic ? 'العودة للحرم الجامعي' : 'Back to campus';
}
