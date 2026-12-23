import 'package:flutter/material.dart';

import '../models/memorial_item.dart';

const ArtPalette _emerald = ArtPalette(
  start: Color(0xFF0E6B52),
  end: Color(0xFF063B31),
  accent: Color(0xFFF2C14E),
);

const ArtPalette _amber = ArtPalette(
  start: Color(0xFF8A4B12),
  end: Color(0xFF3B1E07),
  accent: Color(0xFFFFD27A),
);

const ArtPalette _navy = ArtPalette(
  start: Color(0xFF173A61),
  end: Color(0xFF091A2E),
  accent: Color(0xFFF4C95D),
);

const ArtPalette _teal = ArtPalette(
  start: Color(0xFF0B5B68),
  end: Color(0xFF052D38),
  accent: Color(0xFFF6D186),
);

const ArtPalette _rose = ArtPalette(
  start: Color(0xFF6D344A),
  end: Color(0xFF321722),
  accent: Color(0xFFF5CD8A),
);

const ArtPalette _sand = ArtPalette(
  start: Color(0xFF7B5A2E),
  end: Color(0xFF382615),
  accent: Color(0xFFFFD98A),
);

const ArtPalette _indigo = ArtPalette(
  start: Color(0xFF26355F),
  end: Color(0xFF10182F),
  accent: Color(0xFFF3C969),
);

const ArtPalette _olive = ArtPalette(
  start: Color(0xFF465522),
  end: Color(0xFF1E2810),
  accent: Color(0xFFF1D37C),
);

const ArtPalette _plum = ArtPalette(
  start: Color(0xFF4A2D5E),
  end: Color(0xFF20142B),
  accent: Color(0xFFF3C56B),
);

const List<MemorialItem> kMemorialItems = <MemorialItem>[
  MemorialItem(
    id: 'shahid-al-wajib',
    title: 'شهيد الواجب',
    tag: 'جندي أول',
    unit: 'سلاح المشاة',
    region: 'دارفور',
    dateLabel: 'ذكرى خالدة',
    story:
        'وقف في الصف الأول حين كان الوطن يحتاج إلى من يحميه. لم تكن الخطوة الأخيرة سوى امتداد لعمرٍ من الانضباط والوفاء. بقي اسمه في ذاكرة رفاقه، وبقيت صورته عنوانًا لمعنى التضحية.',
    quote: 'الواجبُ طريقٌ لا يعرف التراجع.',
    kind: MemorialKind.martyr,
    emblemIcon: Icons.shield_rounded,
    palette: _emerald,
    motif: ArtMotif.sunrise,
    artSeed: 11,
    isFeatured: true,
  ),
  MemorialItem(
    id: 'asad-al-hudud',
    title: 'أسد الحدود',
    tag: 'رقيب',
    unit: 'حرس الحدود',
    region: 'الحدود الشرقية',
    dateLabel: 'ذكرى خالدة',
    story:
        'أمضى سنواته حارسًا على خطوط الوطن، لا تغيب عينه عن الأفق ولا يهدأ قلبه إلا حين يطمئن أن الديار في أمان. علّم رفاقه أن الشجاعة ليست صوتًا عاليًا، بل ثباتًا هادئًا في أصعب اللحظات.',
    quote: 'الحدودُ أمانةٌ نحملها بأرواحنا.',
    kind: MemorialKind.martyr,
    emblemIcon: Icons.military_tech_rounded,
    palette: _amber,
    motif: ArtMotif.peaks,
    artSeed: 22,
  ),
  MemorialItem(
    id: 'hami-al-diyar',
    title: 'حامي الديار',
    tag: 'عريف',
    unit: 'الدفاع الجوي',
    region: 'الخرطوم',
    dateLabel: 'ذكرى خالدة',
    story:
        'كان يراقب السماء بعينٍ لا تنام، ويؤمن أن أمان الناس يبدأ من يقظته. في ليلةٍ طويلة لم يغادر موقعه، فظلّت صورته في وجدان من عرفوه رمزًا للحراسة والاطمئنان.',
    quote: 'سماءُ الوطنِ أغلى من كلِّ شيء.',
    kind: MemorialKind.martyr,
    emblemIcon: Icons.workspace_premium_rounded,
    palette: _navy,
    motif: ArtMotif.rays,
    artSeed: 33,
  ),
  MemorialItem(
    id: 'nabd-al-midan',
    title: 'نبض الميدان',
    tag: 'مسعف ميداني',
    unit: 'الخدمات الطبية',
    region: 'كردفان',
    dateLabel: 'ذكرى خالدة',
    story:
        'حمل حقيبته الطبية حيث اشتدّ الخطر، وكان صوته المطمئن أول ما يسمعه المصابون. لم يكن يداوي الجروح فقط، بل يزرع في القلوب رجاءً لا ينطفئ. رحل جسده وبقي نبض عطائه في كل من أنقذه.',
    quote: 'حين يُدعى النداء، يكون العطاء أول من يجيب.',
    kind: MemorialKind.martyr,
    emblemIcon: Icons.volunteer_activism_rounded,
    palette: _teal,
    motif: ArtMotif.river,
    artSeed: 44,
  ),
  MemorialItem(
    id: 'shahidat-al-ataa',
    title: 'شهيدة العطاء',
    tag: 'ممرضة عسكرية',
    unit: 'الخدمات الطبية',
    region: 'السودان',
    dateLabel: 'ذكرى خالدة',
    story:
        'كانت يداها الصغيرتان تحملان أثرًا كبيرًا؛ في كل خيمةٍ طبية تركت بسمةً وخففت ألمًا. لم تتردد حين احتاجها المرضى، فمنحتهم من وقتها وقوتها حتى صار اسمها مرادفًا للرحمة والصبر.',
    quote: 'الرحمةُ شجاعةٌ لا تعرف الوجع.',
    kind: MemorialKind.martyr,
    emblemIcon: Icons.favorite_rounded,
    palette: _rose,
    motif: ArtMotif.sunrise,
    artSeed: 55,
  ),
  MemorialItem(
    id: 'ishraqat-al-alam',
    title: 'إشراقة العلم',
    tag: 'لوحة تذكارية',
    unit: 'القوات المسلحة السودانية',
    region: 'السودان',
    dateLabel: 'مناسبة وطنية',
    story:
        'في كل صباح يرتفع العلم ليقول إن الوطن باقٍ بأبنائه. لوحة تحتفي بوقفة الانضباط والاعتزاز خلف الراية، وبذلك المشهد الذي يختصر علاقة الجيش بالشعب: عهدٌ يُجدَّد كل يوم، وولاءٌ لا يساوم عليه.',
    quote: 'العلمُ رمزُ وحدةٍ يجمع أبناء الوطن.',
    kind: MemorialKind.army,
    emblemIcon: Icons.flag_rounded,
    palette: _sand,
    motif: ArtMotif.rays,
    artSeed: 66,
  ),
  MemorialItem(
    id: 'ahd-al-harasa',
    title: 'عهد الحراسة',
    tag: 'لوحة تذكارية',
    unit: 'القوات المسلحة السودانية',
    region: 'السودان',
    dateLabel: 'ذاكرة الحراسة',
    story:
        'حين يخلد الناس إلى النوم، تبقى عيون الحراسة مفتوحة على الوطن. لا يطلب هؤلاء الأبطال ضوءًا ولا شهرة، بل يقفون في الظل ليكون الصباح آمنًا. لوحة توثّق ذلك العهد الصامت بين الجندي والوطن.',
    quote: 'في هدوء الليلِ يسهرُ من يحب.',
    kind: MemorialKind.army,
    emblemIcon: Icons.nightlight_round,
    palette: _indigo,
    motif: ArtMotif.night,
    artSeed: 77,
  ),
  MemorialItem(
    id: 'rijal-al-muhamat',
    title: 'رجال المهمات',
    tag: 'لوحة تذكارية',
    unit: 'سلاح المهندسين',
    region: 'السودان',
    dateLabel: 'ذاكرة البناء',
    story:
        'يفتحون الطريق قبل أن يمرّ الآخرون، ويبنون الجسور حيث كانت الفجوة. لا يبحثون عن الأضواء، فمهمتهم أن يصل الأمان إلى كل مكان. لوحة تحتفي بالعقول التي تحوّل الصعاب إلى طرقٍ للمستقبل.',
    quote: 'حيث تعجز الطرقُ، يبدأ الإصرار.',
    kind: MemorialKind.army,
    emblemIcon: Icons.engineering_rounded,
    palette: _olive,
    motif: ArtMotif.peaks,
    artSeed: 88,
  ),
  MemorialItem(
    id: 'azimat-al-jundi',
    title: 'عزيمة الجندي',
    tag: 'لوحة تذكارية',
    unit: 'مراكز التدريب',
    region: 'السودان',
    dateLabel: 'مسيرة العطاء',
    story:
        'من فجرٍ إلى فجرٍ يتشكّل الجندي: انضباطٌ في الخطوة، وإصرارٌ في التدريب، ووفاءٌ لقسمٍ قيل بصدق. في كل غبار ميدان قصة كفاح صغيرة، تصنع مع غيرها رجالًا يحملون مسؤولية الوطن بثبات.',
    quote: 'قبل أن يكون الثباتُ مهارةً، كان عزيمة.',
    kind: MemorialKind.army,
    emblemIcon: Icons.terrain_rounded,
    palette: _plum,
    motif: ArtMotif.dunes,
    artSeed: 99,
  ),
];
