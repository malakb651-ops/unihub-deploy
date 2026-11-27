enum AssistantLanguage { english, arabic }

class AssistantLocalizations {
  const AssistantLocalizations(this.language);

  final AssistantLanguage language;

  bool get isArabic => language == AssistantLanguage.arabic;

  String get appTitle => 'UniMind AI';

  String get appSubtitle =>
      isArabic ? 'مساعدك الذكي داخل الجامعة' : 'Your Smart Campus Assistant';

  String get newChat => isArabic ? 'محادثة جديدة' : 'New chat';

  String get ready => isArabic ? 'جاهز للمساعدة' : 'Ready';

  String get listening => isArabic ? 'أستمع إليك...' : 'Listening';

  String get thinking => isArabic ? 'أفكر...' : 'Thinking';

  String get speaking => isArabic ? 'أتحدث...' : 'Speaking';

  String get welcomeTitle =>
      isArabic ? 'أهلاً بك في UniMind AI!' : 'Hello, welcome to UniMind AI!';

  String get welcomeDescription => isArabic
      ? 'مساعدك الذكي في الجامعة. اسألني عن المباني والمعامل والخدمات الجامعية.'
      : 'Your smart campus companion. Ask me about university locations, services, and more.';

  String get readyToHelp =>
      isArabic ? 'أنا جاهز لمساعدتك' : 'Ready to help you';

  String get suggestionsTitle =>
      isArabic ? 'كيف يمكنني مساعدتك؟' : 'What can I help you with?';

  String get inputHint =>
      isArabic ? 'اسأل UniMind AI عن أي شيء...' : 'Ask UniMind AI anything...';

  String get voiceMessage => isArabic ? 'رسالة صوتية' : 'Voice message';

  String get sendMessage => isArabic ? 'إرسال الرسالة' : 'Send message';

  String get cancel => isArabic ? 'إلغاء' : 'Cancel';

  String get confirmNewChat =>
      isArabic ? 'هل تريد بدء محادثة جديدة؟' : 'Start a new chat?';

  String get clearConversationWarning => isArabic
      ? 'سيتم مسح المحادثة الحالية. لا يمكن التراجع عن هذا الإجراء.'
      : 'Your current conversation will be cleared. This action cannot be undone.';

  String get campusMapTitle => isArabic ? 'خريطة الحرم الجامعي' : 'Campus Map';

  String get universityName =>
      isArabic ? 'جامعة الدلتا التكنولوجية' : 'Delta Technological University';

  String get campusMarker => isArabic ? 'موقع الجامعة' : 'University Campus';

  String get zoomIn => isArabic ? 'تكبير الخريطة' : 'Zoom in';

  String get zoomOut => isArabic ? 'تصغير الخريطة' : 'Zoom out';

  String get recenterMap =>
      isArabic ? 'العودة إلى موقع الجامعة' : 'Recenter map';

  String get campusMapHint => isArabic
      ? 'يظهر هنا موقع الحرم الجامعي. اسأل UniMind AI عن المباني والخدمات الجامعية.'
      : 'The university campus is displayed here. Ask UniMind AI about campus buildings and services.';

  String get demoLocationOnly =>
      isArabic ? 'موقع توضيحي غير معتمد' : 'Demo location only';

  List<String> get suggestions => isArabic
      ? [
          'أين يوجد معمل الحاسب؟',
          'ما الخدمات التي تقدمها الجامعة؟',
          'ساعدني في العثور على قاعة دراسية',
          'كيف أصل إلى خدمات شؤون الطلاب؟',
        ]
      : [
          'Where is the computer lab?',
          'What services does the university offer?',
          'Help me find a classroom',
          'How can I get student services?',
        ];
}
