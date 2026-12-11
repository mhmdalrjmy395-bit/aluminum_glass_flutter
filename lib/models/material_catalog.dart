class CatalogItem {
  final String id;
  final String category;
  final String name;
  final String? englishName;
  final String? code;
  final String? supplier;
  final String colorHex;
  final double? thicknessMm;
  final double? stockLengthMm;
  final String? transparency;
  final String? description;
  final Map<String, dynamic> specs;

  CatalogItem({
    required this.id,
    required this.category,
    required this.name,
    this.englishName,
    this.code,
    this.supplier,
    required this.colorHex,
    this.thicknessMm,
    this.stockLengthMm,
    this.transparency,
    this.description,
    this.specs = const {},
  });
}

class DefaultCatalog {
  // ============================================
  // 🪟 مكتبة الزجاج الكاملة - 12 نوع
  // ============================================
  static List<CatalogItem> get glass => [
    CatalogItem(
      id: 'g_clear',
      category: 'glass',
      name: 'زجاج شفاف',
      englishName: 'Clear Glass',
      colorHex: '#E3F2FD',
      thicknessMm: 5,
      transparency: 'شفاف',
      description: 'شفاف عديم اللون تقريباً، مع انعكاس خفيف جداً',
    ),
    CatalogItem(
      id: 'g_blue',
      category: 'glass',
      name: 'زجاج أزرق',
      englishName: 'Blue Tinted',
      colorHex: '#64B5F6',
      thicknessMm: 5,
      transparency: 'شفاف',
      description: 'أزرق فاتح أو متوسط حسب العينة',
    ),
    CatalogItem(
      id: 'g_green',
      category: 'glass',
      name: 'زجاج أخضر',
      englishName: 'Green Tinted',
      colorHex: '#81C784',
      thicknessMm: 5,
      transparency: 'شفاف',
      description: 'أخضر حسب العينة',
    ),
    CatalogItem(
      id: 'g_grey',
      category: 'glass',
      name: 'زجاج رمادي',
      englishName: 'Grey Tinted',
      colorHex: '#9E9E9E',
      thicknessMm: 5,
      transparency: 'شفاف',
      description: 'درجة رمادية متوسطة',
    ),
    CatalogItem(
      id: 'g_bronze',
      category: 'glass',
      name: 'زجاج برونزي',
      englishName: 'Bronze Tinted',
      colorHex: '#8D6E63',
      thicknessMm: 5,
      transparency: 'شفاف',
      description: 'بني برونزي دافئ',
    ),
    CatalogItem(
      id: 'g_frosted',
      category: 'glass',
      name: 'زجاج مصنفر',
      englishName: 'Frosted Glass',
      colorHex: '#ECEFF1',
      thicknessMm: 5,
      transparency: 'شبه شفاف',
      description: 'أبيض شبه شفاف، يمرر الضوء ويقلل وضوح الرؤية',
    ),
    CatalogItem(
      id: 'g_reflective',
      category: 'glass',
      name: 'زجاج عاكس',
      englishName: 'Reflective Glass',
      colorHex: '#B0BEC5',
      thicknessMm: 6,
      transparency: 'عاكس',
      description: 'سطح عاكس بدرجات مختلفة حسب لون الطبقة',
    ),
    CatalogItem(
      id: 'g_patterned',
      category: 'glass',
      name: 'زجاج مزخرف / مخطط',
      englishName: 'Patterned / Fluted',
      colorHex: '#CFD8DC',
      thicknessMm: 5,
      transparency: 'شبه شفاف',
      description: 'نقوش أو خطوط على السطح حسب النقشة',
    ),
    CatalogItem(
      id: 'g_tempered',
      category: 'glass',
      name: 'زجاج مقسّى',
      englishName: 'Tempered Glass',
      colorHex: '#E0F7FA',
      thicknessMm: 6,
      transparency: 'شفاف',
      description: 'معالج حرارياً لزيادة المقاومة، يتفتت عند الكسر بطريقة آمنة',
    ),
    CatalogItem(
      id: 'g_laminated',
      category: 'glass',
      name: 'زجاج مصفّح',
      englishName: 'Laminated Glass',
      colorHex: '#FFF9C4',
      thicknessMm: 8,
      transparency: 'شفاف',
      description: 'طبقتان أو أكثر بينهما طبقة رابطة تبقي الشظايا متماسكة',
    ),
    CatalogItem(
      id: 'g_double',
      category: 'glass',
      name: 'زجاج مزدوج',
      englishName: 'Double Glazing / IGU',
      colorHex: '#E8F5E9',
      thicknessMm: 24,
      transparency: 'شفاف',
      description: 'وحدة من لوحين أو أكثر بينها فراغ وفاصل لعزل حراري وصوتي',
    ),
    CatalogItem(
      id: 'g_low_e',
      category: 'glass',
      name: 'زجاج منخفض الانبعاثية',
      englishName: 'Low-E Glass',
      colorHex: '#F3E5F5',
      thicknessMm: 6,
      transparency: 'شفاف',
      description: 'طبقة خاصة لتحسين الأداء الحراري وتقليل انتقال الحرارة',
    ),
  ];

  // ============================================
  // 🔩 مكتبة قطاعات الألمنيوم
  // ============================================
  static List<CatalogItem> get profiles => [
    CatalogItem(
      id: 'p_frame',
      category: 'profile',
      name: 'إطار خارجي',
      englishName: 'Outer Frame',
      code: 'FR-01',
      colorHex: '#455A64',
      stockLengthMm: 6000,
      description: 'يحيط بالطاق ويثبت في الفتحة',
    ),
    CatalogItem(
      id: 'p_sash',
      category: 'profile',
      name: 'إطار ضلفة',
      englishName: 'Sash Frame',
      code: 'SH-01',
      colorHex: '#546E7A',
      stockLengthMm: 6000,
      description: 'يحيط بالجزء المتحرك',
    ),
    CatalogItem(
      id: 'p_mullion',
      category: 'profile',
      name: 'قائم رأسي',
      englishName: 'Mullion / Stile',
      code: 'ML-01',
      colorHex: '#37474F',
      stockLengthMm: 6000,
      description: 'تقسيم أو عضو رأسي',
    ),
    CatalogItem(
      id: 'p_transom',
      category: 'profile',
      name: 'عارضة أفقية',
      englishName: 'Transom / Rail',
      code: 'TR-01',
      colorHex: '#37474F',
      stockLengthMm: 6000,
      description: 'عضو أفقي للتقسيم أو ربط الضلفة',
    ),
    CatalogItem(
      id: 'p_bead',
      category: 'profile',
      name: 'حلية زجاج',
      englishName: 'Glazing Bead',
      code: 'BD-01',
      colorHex: '#607D8B',
      stockLengthMm: 6000,
      description: 'يثبت الزجاج داخل الإطار',
    ),
    CatalogItem(
      id: 'p_track',
      category: 'profile',
      name: 'سكة سحاب',
      englishName: 'Track',
      code: 'TK-01',
      colorHex: '#263238',
      stockLengthMm: 6000,
      description: 'مسار حركة ضلفة السحاب',
    ),
  ];

  // ============================================
  // ⛓️ مكتبة الحديد
  // ============================================
  static List<CatalogItem> get iron => [
    CatalogItem(
      id: 'iron_angle',
      category: 'iron',
      name: 'زاوية حديد',
      englishName: 'Iron Angle',
      code: 'IA-01',
      colorHex: '#37474F',
      thicknessMm: 4,
      stockLengthMm: 6000,
      description: 'زاوية حديدية صلبة لهياكل الدعم',
    ),
    CatalogItem(
      id: 'iron_tube',
      category: 'iron',
      name: 'تيوب حديد (مربع/مستطيل)',
      englishName: 'Iron Tube / Box Section',
      code: 'IT-01',
      colorHex: '#263238',
      thicknessMm: 2,
      stockLengthMm: 6000,
      description: 'مواسير وتيوبات حديدية للأبواب والحمايات',
    ),
    CatalogItem(
      id: 'iron_sheet',
      category: 'iron',
      name: 'صاج حديد',
      englishName: 'Iron Sheet',
      code: 'IS-01',
      colorHex: '#455A64',
      thicknessMm: 3,
      description: 'ألواح صاج حديد للتغطية والحشو',
    ),
    CatalogItem(
      id: 'iron_bar',
      category: 'iron',
      name: 'سيخ حديد مصمت',
      englishName: 'Solid Iron Bar',
      code: 'IB-01',
      colorHex: '#212121',
      thicknessMm: 12,
      stockLengthMm: 6000,
      description: 'سيخ حديد للحمايات والشبابيك',
    ),
  ];

  // ============================================
  // 🪵 الحشوات والشبك
  // ============================================
  static List<CatalogItem> get panels => [
    CatalogItem(
      id: 'n_panel',
      category: 'panel',
      name: 'حشوة مغلقة',
      englishName: 'Panel Infill',
      colorHex: '#BCAAA4',
      thicknessMm: 18,
      description: 'لوح غير زجاجي يملأ مساحة ضمن التصميم',
    ),
    CatalogItem(
      id: 'n_insect_screen',
      category: 'screen',
      name: 'شبك ناموس',
      englishName: 'Insect Screen',
      colorHex: '#78909C',
      thicknessMm: 1,
      description: 'شبك يثبت ضمن إطار مناسب',
    ),
    CatalogItem(
      id: 'n_metal_screen',
      category: 'screen',
      name: 'شبك معدني / حماية',
      englishName: 'Metal Screen',
      colorHex: '#546E7A',
      thicknessMm: 2,
      description: 'نوع مختلف يحتاج مواصفات مادة وفتحات',
    ),
  ];

  // ============================================
  // 🔧 الإكسسوارات
  // ============================================
  static List<CatalogItem> get accessories => [
    CatalogItem(
      id: 'a_handle',
      category: 'accessory',
      name: 'مقبض',
      englishName: 'Handle',
      colorHex: '#212121',
      description: 'فتح وإغلاق الضلفة',
    ),
    CatalogItem(
      id: 'a_hinge',
      category: 'accessory',
      name: 'مفصلة',
      englishName: 'Hinge',
      colorHex: '#424242',
      description: 'ربط الضلفة المفصلية بالإطار',
    ),
    CatalogItem(
      id: 'a_roller',
      category: 'accessory',
      name: 'بكرة',
      englishName: 'Roller',
      colorHex: '#424242',
      description: 'تسهيل حركة ضلفة السحاب',
    ),
    CatalogItem(
      id: 'a_lock',
      category: 'accessory',
      name: 'قفل',
      englishName: 'Lock',
      colorHex: '#212121',
      description: 'إغلاق وتأمين الضلفة',
    ),
    CatalogItem(
      id: 'a_corner',
      category: 'accessory',
      name: 'زاوية تجميع',
      englishName: 'Corner Cleat',
      code: 'CC-01',
      colorHex: '#616161',
      description: 'وصلة لربط أعضاء الإطار',
    ),
    CatalogItem(
      id: 'a_connector',
      category: 'accessory',
      name: 'وصلة',
      englishName: 'Connector / Joiner',
      code: 'CN-01',
      colorHex: '#757575',
      description: 'ربط قطعتين حسب تصميم النظام',
    ),
    CatalogItem(
      id: 'a_gasket',
      category: 'accessory',
      name: 'جلد إحكام',
      englishName: 'Gasket / Seal',
      colorHex: '#212121',
      description: 'إحكام ومنع تسرب الهواء أو الماء',
    ),
    CatalogItem(
      id: 'a_stopper',
      category: 'accessory',
      name: 'محدد حركة',
      englishName: 'Stopper',
      colorHex: '#424242',
      description: 'تحديد نهاية الحركة',
    ),
  ];
}
