import '../../models/assistant_reply.dart';
import '../../models/conversation_turn.dart';
import '../../models/campus_location.dart';
import 'assistant_repository.dart';

class MockAssistantRepository implements AssistantRepository {
  static const List<_CampusFacility> _facilities = [
    _CampusFacility(
      id: 'mechatronics-cnc',
      nameEn: 'CNC Machining Workshop',
      nameAr: 'ورشة التشغيل والتصنيع باستخدام CNC',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn:
          'Practical training on CNC software, miniature CNC machines, '
          'and industrial-level CNC machining equipment.',
      descriptionAr:
          'التدريب العملي على برامج ماكينات CNC والماكينات المصغرة '
          'وماكينات التشغيل على المستوى الصناعي.',
      keywords: [
        'cnc',
        'computer numerical control',
        'cnc workshop',
        'cnc lab',
        'ماكينات cnc',
        'ورشة cnc',
        'التصنيع بالحاسب',
        'التشغيل باستخدام الحاسب',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-pneumatics-hydraulics',
      nameEn: 'Pneumatics and Hydraulics Lab',
      nameAr: 'معمل تطبيقات النيوماتيك والهيدروليك',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn:
          'Practical training on pneumatic and hydraulic control systems.',
      descriptionAr: 'التدريب على أنظمة التحكم باستخدام الهواء والموائع.',
      keywords: [
        'pneumatics',
        'pneumatic',
        'hydraulics',
        'hydraulic',
        'pneumatics lab',
        'hydraulics lab',
        'نيوماتيك',
        'نيوماتيكس',
        'هيدروليك',
        'هيدروليكس',
        'الهواء والموائع',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-robotics',
      nameEn: 'Robotics Systems Lab',
      nameAr: 'معمل أنظمة الروبوتات',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn:
          'Practical training and applications related to robotics systems.',
      descriptionAr: 'التدريب والتطبيق العملي على أنظمة الروبوتات.',
      keywords: [
        'robotics',
        'robot',
        'robotics lab',
        'robot lab',
        'روبوت',
        'الروبوتات',
        'معمل الروبوتات',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-process-control',
      nameEn: 'Industrial Process Control Lab',
      nameAr: 'معمل تكنولوجيا التحكم في العمليات الصناعية',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn:
          'Practical training on monitoring and controlling industrial '
          'production processes.',
      descriptionAr:
          'التدريب العملي على إدارة ومراقبة والتحكم في العمليات الإنتاجية '
          'باستخدام أنظمة التحكم.',
      keywords: [
        'industrial process control',
        'process control lab',
        'industrial control',
        'التحكم في العمليات الصناعية',
        'معمل التحكم في العمليات',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-automatic-control',
      nameEn: 'Automatic Control Lab',
      nameAr: 'معمل التحكم الآلي',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn: 'Practical training on classical control systems.',
      descriptionAr: 'التدريب على أنظمة التحكم الكلاسيكي.',
      keywords: [
        'automatic control',
        'automatic control lab',
        'classic control',
        'control lab',
        'التحكم الآلي',
        'التحكم الكلاسيكي',
        'معمل التحكم',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-plc',
      nameEn: 'PLC Lab',
      nameAr: 'معمل التحكم المنطقي المبرمج PLC',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn:
          'Practical training on Programmable Logic Controllers (PLC).',
      descriptionAr: 'التدريب العملي على وحدات التحكم المنطقي المبرمج PLC.',
      keywords: [
        'plc',
        'plc lab',
        'programmable logic controller',
        'programmable controllers',
        'التحكم المنطقي المبرمج',
        'معمل plc',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-embedded',
      nameEn: 'Computer Applications 2 - Embedded Systems',
      nameAr: 'معمل تطبيقات حاسب 2 والأنظمة المضمنة',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn: 'Practical training related to embedded systems.',
      descriptionAr:
          'تدريبات تطبيقية مرتبطة بالأنظمة المضمنة Embedded Systems.',
      keywords: [
        'embedded',
        'embedded systems',
        'embedded systems lab',
        'computer applications 2',
        'computer lab',
        'تطبيقات حاسب 2',
        'معمل الحاسب',
        'الأنظمة المضمنة',
      ],
    ),
    _CampusFacility(
      id: 'mechatronics-systems',
      nameEn: 'Mechatronics Systems Lab',
      nameAr: 'معمل أنظمة الميكاترونكس',
      programEn: 'Mechatronics Technology',
      programAr: 'تكنولوجيا الميكاترونكس',
      descriptionEn: 'Practical training on integrated mechatronics systems.',
      descriptionAr: 'التدريب العملي على أنظمة الميكاترونكس المتكاملة.',
      keywords: [
        'mechatronics systems',
        'mechatronics system lab',
        'mechatronics lab',
        'أنظمة الميكاترونكس',
        'معمل الميكاترونكس',
      ],
    ),
    _CampusFacility(
      id: 'autotronics-vehicle-models',
      nameEn: 'Vehicle Models Lab',
      nameAr: 'معمل النماذج',
      programEn: 'Autotronics Technology',
      programAr: 'تكنولوجيا الأوتوترونكس',
      descriptionEn:
          'Training on vehicle braking systems, ABS, electric steering, '
          'and suspension systems.',
      descriptionAr:
          'التدريب على أنظمة فرامل السيارات وABS والتوجيه الكهربائي '
          'وأنظمة التعليق.',
      keywords: [
        'vehicle models',
        'vehicle models lab',
        'model lab',
        'brakes lab',
        'abs',
        'معمل النماذج',
        'أنظمة الفرامل',
        'نظام abs',
        'التوجيه الكهربائي',
      ],
    ),
    _CampusFacility(
      id: 'autotronics-transmission',
      nameEn: 'Automatic Transmission Lab',
      nameAr: 'معمل النقل الأوتوماتيكي',
      programEn: 'Autotronics Technology',
      programAr: 'تكنولوجيا الأوتوترونكس',
      descriptionEn:
          'Training on automatic transmission systems, including CVT '
          'and DCT, and their components.',
      descriptionAr:
          'التدريب على أنظمة النقل الأوتوماتيكي، ومنها CVT وDCT '
          'والتعرف على مكوناتها.',
      keywords: [
        'automatic transmission',
        'transmission lab',
        'gearbox',
        'cvt',
        'dct',
        'معمل النقل الأوتوماتيكي',
        'الفتيس الأوتوماتيك',
        'ناقل الحركة',
      ],
    ),
    _CampusFacility(
      id: 'autotronics-ignition-hybrid',
      nameEn: 'Ignition and Hybrid Labs',
      nameAr: 'معامل الإشعال والأنظمة الهجينة',
      programEn: 'Autotronics Technology',
      programAr: 'تكنولوجيا الأوتوترونكس',
      descriptionEn:
          'Training related to vehicle ignition and hybrid technologies.',
      descriptionAr: 'التدريب على أنظمة الإشعال وتقنيات السيارات الهجينة.',
      keywords: [
        'ignition lab',
        'hybrid lab',
        'ignition and hybrid',
        'hybrid vehicles',
        'معمل الإشعال',
        'معمل الهجين',
        'السيارات الهجينة',
      ],
    ),
    _CampusFacility(
      id: 'renewable-basic-energy',
      nameEn: 'Basic Renewable Energy Lab',
      nameAr: 'معمل أساسيات الطاقة المتجددة',
      programEn: 'New and Renewable Energy Technology',
      programAr: 'تكنولوجيا الطاقة الجديدة والمتجددة',
      descriptionEn:
          'Includes training units for solar photovoltaic and thermal '
          'energy, wind, hybrid systems, hydropower, bioenergy, '
          'green hydrogen, and fuel cells.',
      descriptionAr:
          'يضم وحدات للتدريب على الطاقة الشمسية الكهروضوئية والحرارية، '
          'وطاقة الرياح والأنظمة الهجينة والطاقة الكهرومائية والطاقة '
          'الحيوية والهيدروجين الأخضر وخلايا الوقود.',
      keywords: [
        'basic renewable energy',
        'basic renewable energy lab',
        'renewable energy basics',
        'solar energy lab',
        'wind energy',
        'green hydrogen',
        'fuel cells',
        'معمل أساسيات الطاقة المتجددة',
        'الطاقة الشمسية',
        'طاقة الرياح',
        'الهيدروجين الأخضر',
        'خلايا الوقود',
      ],
    ),
    _CampusFacility(
      id: 'renewable-energy-systems',
      nameEn: 'Renewable Energy Systems Lab',
      nameAr: 'معمل أنظمة الطاقة المتجددة',
      programEn: 'New and Renewable Energy Technology',
      programAr: 'تكنولوجيا الطاقة الجديدة والمتجددة',
      descriptionEn:
          'Includes photovoltaic and solar thermal systems, wind energy, '
          'hybrid systems, and energy storage training units.',
      descriptionAr:
          'يضم أنظمة الطاقة الشمسية الكهروضوئية والحرارية وطاقة الرياح '
          'والأنظمة الهجينة ووحدات تدريب على تخزين الطاقة.',
      keywords: [
        'renewable energy systems',
        'renewable systems lab',
        'energy storage',
        'معمل أنظمة الطاقة المتجددة',
        'تخزين الطاقة',
      ],
    ),
    _CampusFacility(
      id: 'renewable-solar-pumping',
      nameEn: 'Solar Pumping Station',
      nameAr: 'محطة الضخ بالخلايا الشمسية',
      programEn: 'New and Renewable Energy Technology',
      programAr: 'تكنولوجيا الطاقة الجديدة والمتجددة',
      descriptionEn:
          'A solar-powered pumping station with a published capacity '
          'of 45 kW. It is used for irrigation of university green areas '
          'and practical student training.',
      descriptionAr:
          'محطة ضخ تعمل بالخلايا الشمسية بقدرة معلنة تصل إلى 45 كيلووات. '
          'تُستخدم في ري المناطق الخضراء بالجامعة وتدريب الطلاب.',
      keywords: [
        'solar pumping',
        'solar pumping station',
        'solar water pump',
        'محطة الضخ',
        'الضخ بالخلايا الشمسية',
        'مضخة شمسية',
      ],
    ),
    _CampusFacility(
      id: 'renewable-electrical-circuits',
      nameEn: 'Electrical, Electronic and Digital Circuits Lab',
      nameAr: 'معمل الدوائر الكهربائية والإلكترونية والرقمية',
      programEn: 'New and Renewable Energy Technology',
      programAr: 'تكنولوجيا الطاقة الجديدة والمتجددة',
      descriptionEn:
          'Training on electrical, electronic, and digital circuits '
          'using laboratory power supplies and measurement instruments.',
      descriptionAr:
          'التدريب على أساسيات الدوائر الكهربائية والإلكترونية والرقمية '
          'باستخدام مصادر التغذية وأجهزة القياس وراسمات الإشارة.',
      keywords: [
        'electrical circuits',
        'electronic circuits',
        'digital circuits',
        'circuits lab',
        'معمل الدوائر الكهربائية',
        'الدوائر الإلكترونية',
        'الدوائر الرقمية',
      ],
    ),
  ];

  @override
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));

    final question = _normalize(message);
    final isArabic = _isArabic(message);

    if (question.isEmpty) {
      return AssistantReply(
        text: isArabic
            ? 'اكتب سؤالك وسأساعدك في معرفة برامج الجامعة ومعاملها وخدماتها.'
            : 'Write your question and I will help you explore university '
                  'programs, facilities, and services.',
      );
    }

    // 1. Official documents (checked BEFORE PDF printing so "print enrollment letter" matches here).
    if (_matchesAny(question, [
      'enrollment letter',
      'official document',
      'official documents',
      'transcript',
      'grade report',
      'اثبات قيد',
      'بيان درجات',
      'مستند رسمي',
      'الاوراق الرسمية',
      'شهادة قيد',
      'خطة كورس',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'لاستخراج مستند رسمي (مثل إثبات قيد أو بيان درجات) من كيوسك UniHub:\n'
                  '1. ارجع إلى القائمة الرئيسية واختر «المستندات الرسمية».\n'
                  '2. اختر نوع المستند المطلوب وراجع الرسوم الظاهرة.\n'
                  '3. أكّد الدفع من رصيد المحفظة ليتم طباعة المستند بالعلامة المائية وكود التحقق (QR).'
            : 'To issue an official document (such as an enrollment letter or transcript) from UniHub Kiosk:\n'
                  '1. Return to the Main Menu and select "Official Documents".\n'
                  '2. Choose the document type and review the service fee.\n'
                  '3. Confirm payment from your wallet balance to print the document with a watermark and verification QR code.',
      );
    }

    // 2. Digital Queue / E-Ticket service.
    if (_matchesAny(question, [
      'e-ticket',
      'eticket',
      'queue',
      'ticket',
      'طابور',
      'حجز دور',
      'تذكرة',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'لحجز دور في الطابور الرقمي (E-Ticket):\n'
                  '• اختر «حجز دور في الطابور الرقمي» من القائمة الرئيسية للكيوسك أو من تطبيق الطالب.\n'
                  '• حدّد المكتب أو الخدمة المطلوبة لتحصل على رقم تذكرة فوري، وسيصلك إشعار على موبايلك فور استدعاء دورك.'
            : 'To book a Digital Queue ticket (E-Ticket):\n'
                  '• Select "Digital Queue (E-Ticket)" from the Main Kiosk Menu or the Student App.\n'
                  '• Choose the office or service to get your ticket number, and you will receive a notification when your turn is called.',
      );
    }

    // 3. Specific labs & facilities.
    final facility = _findFacility(question);
    if (facility != null) {
      return _facilityReply(
        facility,
        isArabic: isArabic,
        showLocation: _hasLocationIntent(question),
      );
    }

    // 4. Training & Services Office.
    if (_matchesAny(question, [
      'training and services office',
      'training and service office',
      'training office',
      'training center',
      'training services',
      'career development',
      'مكتب التدريب',
      'مركز التدريب',
      'مكتب الخدمات',
      'مركز التطوير المهني',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'يوجد مكتب التدريب والخدمات في مبنى إدارة الجامعة بجوار المركز الجامعي للتطوير المهني.\n'
                  '(علامة الخريطة تشير إلى موقع الحرم الجامعي العام في قويسنا لعدم توفر خريطة داخلية للمكاتب حالياً.)'
            : 'The Training and Services Office is located in the University Administration Building, next to the University Career Development Center.\n'
                  '(The map pin marks the main Quesna campus as indoor office coordinates are not yet available.)',
        suggestedLocation: CampusLocation(
          id: 'training-office',
          name: isArabic
              ? 'مكتب التدريب والخدمات'
              : 'Training and Services Office',
          building: isArabic
              ? 'مبنى إدارة الجامعة — بجوار مركز التطوير المهني'
              : 'Administration Building — next to Career Development Center',
          description: isArabic
              ? 'مقر قويسنا، جامعة الدلتا التكنولوجية.'
              : 'Quesna Campus, Delta Technological University.',
        ),
      );
    }

    // 5. Programs.
    if (_matchesAny(question, ['mechatronics', 'ميكاترونكس'])) {
      return AssistantReply(
        text: isArabic
            ? 'برنامج تكنولوجيا الميكاترونكس يركز على تكامل الأنظمة الميكانيكية والكهربائية والإلكترونية والتحكم.\n'
                  '• مسارات التدريب: العمليات الصناعية والتحكم، والتحكم والأتمتة.\n'
                  '• المعامل المعلنة: CNC، النيوماتيك والهيدروليك، الروبوتات، التحكم في العمليات الصناعية، التحكم الآلي، PLC، الأنظمة المضمنة، وأنظمة الميكاترونكس.'
            : 'The Mechatronics Technology Program focuses on integrating mechanical, electrical, electronic, and control systems.\n'
                  '• Training paths: Industrial Processes and Control, and Control and Automation.\n'
                  '• Published labs: CNC, Pneumatics & Hydraulics, Robotics, Industrial Process Control, Automatic Control, PLC, Embedded Systems, and Mechatronics Systems.',
      );
    }

    if (_matchesAny(question, [
      'autotronics',
      'vehicle technology',
      'اوتوترونكس',
      'سيارات',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'برنامج تكنولوجيا الأوتوترونكس متخصص في تكنولوجيا السيارات الحديثة وميكانيكا وكهرباء وإلكترونيات السيارات.\n'
                  '• المعامل المعلنة: معمل النماذج (الفرامل وABS)، معمل النقل الأوتوماتيكي (CVT/DCT)، ومعامل الإشعال والأنظمة الهجينة.'
            : 'The Autotronics Technology Program focuses on modern automotive mechanics, electrical systems, and electronics.\n'
                  '• Published labs: Vehicle Models Lab (brakes & ABS), Automatic Transmission Lab (CVT/DCT), and Ignition & Hybrid Labs.',
      );
    }

    if (_matchesAny(question, [
      'renewable energy',
      'new energy',
      'الطاقة المتجددة',
      'الطاقة الجديدة',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'برنامج تكنولوجيا الطاقة الجديدة والمتجددة يغطي الطاقة الشمسية وطاقة الرياح والأنظمة الهجينة والهيدروجين الأخضر وخلايا الوقود.\n'
                  '• المرافق المعلنة: معمل أساسيات الطاقة المتجددة، معمل أنظمة الطاقة المتجددة، ومعمل الدوائر الكهربائية، ومحطة الضخ الشمسية (45 كيلووات).'
            : 'The New and Renewable Energy Technology Program covers solar, wind, hybrid systems, green hydrogen, and fuel cells.\n'
                  '• Published facilities: Basic Renewable Energy Lab, Renewable Energy Systems Lab, Electrical Circuits Lab, and the 45 kW Solar Pumping Station.',
      );
    }

    if (_matchesAny(question, [
      'information technology',
      'it program',
      'تكنولوجيا المعلومات',
      'برنامج المعلومات',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'وفقاً للموقع الرسمي للجامعة، برنامج تكنولوجيا المعلومات يوجد بفرع الجامعة في مدينة السادات، وليس مقر قويسنا.'
            : 'According to the official university website, the Information Technology Program is offered at the Sadat City branch, not the Quesna campus.',
      );
    }

    if (_matchesAny(question, [
      'prosthetics',
      'orthotics',
      'الاطراف الصناعية',
      'الاجهزة التقويمية',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'برنامج تكنولوجيا الأطراف الصناعية والأجهزة التقويمية يشمل تصنيع الأطراف والأجهزة التقويمية والميكانيكا الحيوية والتأهيل.'
            : 'The Prosthetics and Orthotics Technology Program covers prosthetic/orthotic manufacturing, biomechanics, and rehabilitation.',
      );
    }

    if (_matchesAny(question, [
      'refrigeration',
      'air conditioning',
      'hvac',
      'التبريد',
      'التكييف',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'برنامج تكنولوجيا التبريد والتكييف من البرامج التكنولوجية المتاحة بالجامعة.'
            : 'The Refrigeration and Air Conditioning Technology Program is one of the technological programs listed by the university.',
      );
    }

    if (_matchesAny(question, [
      'programs',
      'academic programs',
      'available programs',
      'قويسنا',
      'البرامج',
      'التخصصات',
      'الاقسام',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'البرامج المعلنة في جامعة الدلتا التكنولوجية (مقر قويسنا):\n'
                  '• تكنولوجيا الميكاترونكس\n'
                  '• تكنولوجيا الأوتوترونكس\n'
                  '• تكنولوجيا الطاقة الجديدة والمتجددة\n'
                  '• تكنولوجيا التبريد والتكييف\n'
                  '• تكنولوجيا الأطراف الصناعية والأجهزة التقويمية\n\n'
                  'ملاحظة: برنامج تكنولوجيا المعلومات يُعرض بفرع مدينة السادات.'
            : 'Published programs at Delta Technological University (Quesna Campus):\n'
                  '• Mechatronics Technology\n'
                  '• Autotronics Technology\n'
                  '• New and Renewable Energy Technology\n'
                  '• Refrigeration and Air Conditioning Technology\n'
                  '• Prosthetics and Orthotics Technology\n\n'
                  'Note: Information Technology is listed at the Sadat City branch.',
      );
    }

    // 6. PDF Printing.
    if (_matchesAny(question, ['printing', 'print', 'pdf', 'طباعة', 'اطبع'])) {
      return AssistantReply(
        text: isArabic
            ? 'لطباعة ملف PDF عبر كيوسك UniHub:\n'
                  '1. ارفع الملف أولاً من تطبيق الطالب لتحصل على كود الطلب أو QR.\n'
                  '2. من القائمة الرئيسية للكيوسك اختر «طباعة ملفات PDF» وامسح الـ QR أو أدخل الكود.\n'
                  '3. راجع المعاينة وإعدادات الطباعة ثم اضغط «تأكيد الطباعة».'
            : 'To print a PDF via UniHub Kiosk:\n'
                  '1. Upload the PDF from the Student App to get your Print Code or QR.\n'
                  '2. Select "PDF Printing" from the Main Kiosk Menu and scan the QR or enter the code.\n'
                  '3. Review the preview and settings, then tap Confirm Print.',
      );
    }

    // 7. Student Affairs & Registration.
    if (_matchesAny(question, [
      'registration',
      'admission',
      'enrollment',
      'student affairs',
      'student services',
      'التسجيل',
      'التقديم',
      'القبول',
      'شئون الطلاب',
      'شوون الطلاب',
      'التنسيق',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'لاستفسارات التسجيل وشؤون الطلاب، يرجى مراجعة إدارة شؤون الطلاب بالجامعة (كما يمكنك حجز دور رقمي E-Ticket من القائمة الرئيسية لتجنب الانتظار). يتم القبول الرسمي عبر موقع التنسيق الإلكتروني.'
            : 'For registration and student affairs inquiries, please visit the Student Affairs Office (you can also book a Digital Queue E-Ticket from the Main Menu). Official admission is handled through the national coordination portal.',
        suggestedLocation: _campusLocation(isArabic),
      );
    }

    // 8. General Labs list.
    if (_matchesAny(question, [
      'labs',
      'laboratories',
      'laboratory',
      'workshops',
      'lab',
      'معامل',
      'معمل',
      'ورش',
      'ورشة',
      'لاب',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'أبرز المعامل الموثقة في الجامعة:\n'
                  '• الميكاترونكس: CNC، PLC، الروبوتات، النيوماتيك والهيدروليك، التحكم الآلي، والأنظمة المضمنة.\n'
                  '• الأوتوترونكس: النماذج، النقل الأوتوماتيكي، والإشعال والهجين.\n'
                  '• الطاقة المتجددة: أساسيات الطاقة، أنظمة الطاقة، الدوائر الكهربائية، ومحطة الضخ الشمسية.\n\n'
                  'اسألني عن اسم أي معمل محدد لمعرفة تفاصيله.'
            : 'Verified laboratories at the university include:\n'
                  '• Mechatronics: CNC, PLC, Robotics, Pneumatics & Hydraulics, Automatic Control, and Embedded Systems.\n'
                  '• Autotronics: Vehicle Models, Automatic Transmission, and Ignition & Hybrid.\n'
                  '• Renewable Energy: Basic Energy, Energy Systems, Electrical Circuits, and the Solar Pumping Station.\n\n'
                  'Ask about any specific lab for details.',
        suggestedLocation: _campusLocation(isArabic),
      );
    }

    // 9. Campus location & Map.
    if (_matchesAny(question, [
      'map',
      'campus location',
      'university location',
      'address',
      'location',
      'موقع الجامعة',
      'عنوان الجامعة',
      'فين الجامعة',
      'خريطة',
      'الحرم الجامعي',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'تقع جامعة الدلتا التكنولوجية في قويسنا، محافظة المنوفية، مصر. الموقع الظاهر على الخريطة يشير إلى الحرم الجامعي.'
            : 'Delta Technological University is located in Quesna, Menoufia Governorate, Egypt. The pin on the map marks the main campus.',
        suggestedLocation: _campusLocation(isArabic),
      );
    }

    // 10. General Services.
    if (_matchesAny(question, ['service', 'services', 'خدمة', 'خدمات'])) {
      return AssistantReply(
        text: isArabic
            ? 'الخدمات المتاحة عبر كيوسك UniHub:\n'
                  '• طباعة ملفات PDF المرفوعة من التطبيق.\n'
                  '• استخراج المستندات الرسمية (إثبات قيد / بيان درجات) بكود تحقق QR.\n'
                  '• حجز دور في الطابور الرقمي (E-Ticket).\n'
                  '• المساعد الذكي UniMind وخريطة الحرم الجامعي.'
            : 'Services available on UniHub Kiosk:\n'
                  '• Print uploaded PDF files via QR or print code.\n'
                  '• Issue official documents (enrollment letter / transcript) with QR verification.\n'
                  '• Book a Digital Queue E-Ticket.\n'
                  '• UniMind AI assistant and campus map.',
      );
    }

    // 11. Greeting.
    if (_matchesAny(question, [
      'hi',
      'hello',
      'hey',
      'مرحبا',
      'اهلا',
      'السلام عليكم',
    ])) {
      return AssistantReply(
        text: isArabic
            ? 'أهلاً بك في UniMind AI! اسألني عن برامج جامعة الدلتا التكنولوجية، المعامل، أو كيفية استخدام خدمات الكيوسك.'
            : 'Hello! Welcome to UniMind AI. Ask me about Delta Technological University programs, labs, or kiosk services.',
      );
    }

    return AssistantReply(
      text: isArabic
          ? 'يمكنني مساعدتك في برامج جامعة الدلتا التكنولوجية ومعاملها وخدمات الكيوسك (طباعة PDF، المستندات الرسمية، حجز الدور). جرّب اختيار سؤال جاهز أو كتابة اسم البرنامج أو المعمل.'
          : 'I can help with Delta Technological University programs, labs, and kiosk services (PDF printing, official documents, digital queue). Try tapping a quick question or naming a program or lab.',
    );
  }

  _CampusFacility? _findFacility(String question) {
    for (final facility in _facilities) {
      if (_matchesAny(question, facility.keywords)) {
        return facility;
      }
    }
    return null;
  }

  AssistantReply _facilityReply(
    _CampusFacility facility, {
    required bool isArabic,
    required bool showLocation,
  }) {
    final description = isArabic
        ? facility.descriptionAr
        : facility.descriptionEn;
    final text = isArabic
        ? '${facility.nameAr} تابع لبرنامج ${facility.programAr}.\n\n$description'
        : '${facility.nameEn} is part of the ${facility.programEn} Program.\n\n$description';

    return AssistantReply(
      text: text,
      suggestedLocation: showLocation
          ? CampusLocation(
              id: facility.id,
              name: isArabic ? facility.nameAr : facility.nameEn,
              building: isArabic ? facility.programAr : facility.programEn,
              description: description,
            )
          : null,
    );
  }

  CampusLocation _campusLocation(bool isArabic) {
    return CampusLocation(
      id: 'dtu-campus',
      name: isArabic
          ? 'جامعة الدلتا التكنولوجية'
          : 'Delta Technological University',
      building: isArabic
          ? 'قويسنا، محافظة المنوفية، مصر'
          : 'Quesna, Menoufia, Egypt',
      description: isArabic
          ? 'موقع الحرم الجامعي الرئيسي.'
          : 'Main university campus location.',
    );
  }

  bool _hasLocationIntent(String question) {
    return _matchesAny(question, [
      'where',
      'location',
      'find',
      'directions',
      'navigate',
      'map',
      'فين',
      'مكان',
      'موقع',
      'اين',
      'ازاي اوصل',
      'ازاي اروح',
      'كيف اصل',
      'خريطة',
    ]);
  }

  bool _matchesAny(String question, List<String> keywords) {
    for (final keyword in keywords) {
      final normalizedKeyword = _normalize(keyword);
      if (normalizedKeyword.isEmpty) continue;

      final isArabicKeyword = RegExp(r'[\u0600-\u06FF]')
          .hasMatch(normalizedKeyword);

      if (isArabicKeyword) {
        if (question.contains(normalizedKeyword)) return true;
      } else {
        final pattern = RegExp(
          r'(^|\s)' + RegExp.escape(normalizedKeyword) + r'(\s|$)',
        );
        if (pattern.hasMatch(question)) return true;
      }
    }
    return false;
  }

  /// Normalizes English case, punctuation, and Arabic letter variants.
  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '') // Arabic diacritics
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'[؟?!.,:;()\[\]{}"“”]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isArabic(String value) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(value);
  }
}

class _CampusFacility {
  const _CampusFacility({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.programEn,
    required this.programAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.keywords,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String programEn;
  final String programAr;
  final String descriptionEn;
  final String descriptionAr;
  final List<String> keywords;
}
