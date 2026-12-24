import 'package:flutter/material.dart';

class PhraseCategory {
  final String id;
  final String label;
  final IconData icon;

  const PhraseCategory({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class HumblePhrase {
  final String id;
  final String categoryId;
  final String text;
  final String insight;
  final String practice;

  const HumblePhrase({
    required this.id,
    required this.categoryId,
    required this.text,
    required this.insight,
    required this.practice,
  });
}

class Guide {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String summary;
  final List<String> practices;
  final List<String> cautions;
  final String closing;

  const Guide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.summary,
    required this.practices,
    required this.cautions,
    required this.closing,
  });
}

class ScenarioOption {
  final String text;
  final bool isBest;
  final String feedback;

  const ScenarioOption({
    required this.text,
    required this.isBest,
    required this.feedback,
  });
}

class Scenario {
  final String id;
  final String question;
  final List<ScenarioOption> options;

  const Scenario({
    required this.id,
    required this.question,
    required this.options,
  });

  ScenarioOption get bestOption =>
      options.firstWhere((option) => option.isBest);
}

const List<PhraseCategory> phraseCategories = [
  PhraseCategory(
      id: 'self', label: 'مع النفس', icon: Icons.self_improvement_rounded),
  PhraseCategory(id: 'people', label: 'مع الناس', icon: Icons.groups_rounded),
  PhraseCategory(id: 'love', label: 'في الحب', icon: Icons.favorite_rounded),
  PhraseCategory(
      id: 'trust', label: 'مع من أخلص لك', icon: Icons.handshake_rounded),
];

const List<HumblePhrase> phrases = [
  HumblePhrase(
    id: 'self-1',
    categoryId: 'self',
    text: 'التواضع أن تعرف قيمتك دون أن تحتاج إلى إثباتها.',
    insight:
        'الثقة الهادئة لا ترفع صوتها ولا تنتظر تصفيقًا. من عرف قدره استغنى عن المقارنة.',
    practice: 'اليوم: استمع أكثر مما تتحدث في أول حوار تدخله.',
  ),
  HumblePhrase(
    id: 'self-2',
    categoryId: 'self',
    text: 'من عرف عيوبه لم يعد بحاجة إلى إخفائها.',
    insight:
        'الاعتراف بالنقص أول خطوات النضج. المتواضع يراجع نفسه بهدوء، لا ليحقرها بل ليصلحها.',
    practice: 'اسأل نفسك قبل النوم: ما الذي أستطيع تحسينه غدًا؟',
  ),
  HumblePhrase(
    id: 'self-3',
    categoryId: 'self',
    text: 'كن كالسنبلة الممتلئة: تزداد انحناءً كلما ازدادت خيرًا.',
    insight:
        'كلما كبرت معرفتك وخيرك، اتسع قلبك للناس وللنصيحة وللتعلم من كل أحد.',
    practice: 'تعلّم اليوم شيئًا جديدًا من شخص لم تتوقع أن تتعلم منه.',
  ),
  HumblePhrase(
    id: 'people-1',
    categoryId: 'people',
    text: 'الكلمة الطيبة ليست ضعفًا، بل قوة تعرف كيف تحتوي.',
    insight:
        'ليس كل رد يحتاج إلى حدّة. أحيانًا يكون لين الكلمة أقدر على إصلاح ما كسرته المعارضة.',
    practice: 'اختر كلمة لطيفة واحدة ستقولها اليوم لمن تختلف معه.',
  ),
  HumblePhrase(
    id: 'people-2',
    categoryId: 'people',
    text: 'اعتذر بصدق، فالكبر أن تتمسك بالخطأ لا أن تعتذر منه.',
    insight:
        'الاعتذار الصادق لا ينقص قدرك، بل يكشف شجاعتك ويمنح العلاقة فرصة للشفاء.',
    practice: 'إن كانت بينك وبين أحد جفوة، فابدأ باعتذار واضح اليوم.',
  ),
  HumblePhrase(
    id: 'people-3',
    categoryId: 'people',
    text: 'من رفع نفسه بإنقاص الناس، خسر الاثنين: الناس ونفسه.',
    insight:
        'المقارنة تأكل الرضا. حين تفرح بخير الآخرين كما تفرح بخيرك، يصبح قلبك أوسع وأهدأ.',
    practice: 'امدح اليوم شخصًا على شيء أحسنتَ فيه أنت، بلا مقارنة.',
  ),
  HumblePhrase(
    id: 'love-1',
    categoryId: 'love',
    text: 'الحب المتواضع أن تحب دون أن تملك، وأن تقترب دون أن تلغي الآخر.',
    insight:
        'القلب المتواضع يحترم مساحة من يحب، ولا يحوّل قربه إلى رقابة أو دين يُستوفى.',
    practice: 'اسأل من تحب: ما الشيء الذي يريحك اليوم؟ ثم أنصت.',
  ),
  HumblePhrase(
    id: 'love-2',
    categoryId: 'love',
    text: 'قل أحبك بفعل هادئ قبل أن تقولها بلسان مرتفع.',
    insight:
        'الحب الصادق يُرى في التفاصيل: في انتظارك، واحترامك، ووفائك، ورفقك حين يخطئ الطرف الآخر.',
    practice: 'قدّم اليوم فعلًا صغيرًا يشعر به من تحب دون أن تذكّره به.',
  ),
  HumblePhrase(
    id: 'love-3',
    categoryId: 'love',
    text: 'من أحبك بصدق لا يحتاج منك إلى أقنعة.',
    insight:
        'المحبة الصافية تمنحك أمانًا لتكون على طبيعتك، وتعلّمك أن تمنح الآخرين الأمان نفسه.',
    practice: 'تحدث اليوم بصدق عن مشاعرك من غير مبالغة ولا مداراة.',
  ),
  HumblePhrase(
    id: 'trust-1',
    categoryId: 'trust',
    text: 'الأمانة أن تحفظ الغائب كما تحفظ الحاضر.',
    insight:
        'من أخلص لك لا يريد منك بطولة تُرى، بل قلبًا يصون سره وغيابه وظهره.',
    practice: 'اذكر من أخلص لك بالخير في مجلس لم يحضره.',
  ),
  HumblePhrase(
    id: 'trust-2',
    categoryId: 'trust',
    text: 'من أخلص لك ليس ملكًا لك، بل أمانة بين يديك.',
    insight:
        'الإخلاص عطاء لا يُلزم صاحبه بالبقاء تحت سلطانك. التواضع أن تشكره ولا تستغل طيبته.',
    practice: 'اسأل من أخلص لك عن حاله، لا عما يستطيع تقديمه لك فقط.',
  ),
  HumblePhrase(
    id: 'trust-3',
    categoryId: 'trust',
    text: 'الوفاء ألا تجعل ثقة أحدهم بك طريقًا لسهولتك.',
    insight:
        'القلب الأمين يحفظ الود في السر والعلن، ولا يستعمل محبة الآخرين سلّمًا لمصالحه.',
    practice: 'راجع اليوم موقفًا تنتظر فيه منفعة: هل فيه حق لأحد غائب؟',
  ),
];

const List<Guide> guides = [
  Guide(
    id: 'elderly',
    title: 'مع كبار السن',
    subtitle: 'وقارٌ وتقدير',
    icon: Icons.elderly_rounded,
    summary:
        'لهم حق التقدير، ولخبرتهم حق الإنصات. برّك بهم يبدأ من تفاصيل صغيرة.',
    practices: [
      'ابدأ بالسلام بوجه طلق وانتظر ردهم باهتمام.',
      'أنصت لهم دون مقاطعة، ولو تكرر الحديث أو طال.',
      'اعرض المساعدة ولا تفرضها، وانتظر موافقتهم.',
      'تحدث معهم بوضوح وهدوء، ولا تجعلهم يشعرون بالعجز.',
    ],
    cautions: [
      'رفع الصوت أو الجدال في تفاصيل لا تستحق.',
      'السخرية من بطء الحركة أو نسيان الحديث.',
      'تجاهل رأيهم بحجة أن الزمن تغيّر.',
    ],
    closing: 'من لم يوقّر كبيرًا، لم يعرف للصغير حقًا.',
  ),
  Guide(
    id: 'young',
    title: 'مع صغار السن',
    subtitle: 'رحمةٌ وبناء',
    icon: Icons.child_care_rounded,
    summary:
        'الطفل والفتى يتعلمون من نظراتنا قبل كلماتنا. امنحهم أمانًا وحدودًا بلطف.',
    practices: [
      'انزل إلى مستوى نظرهم وتحدث إليهم بلغة واضحة.',
      'احترم مشاعرهم ولا تسخر من خوفهم أو رأيهم.',
      'كن قدوة بالفعل قبل أن تطلب منهم السلوك.',
      'امدح المحاولة الصادقة حتى لو لم يكتمل النجاح.',
    ],
    cautions: [
      'المقارنة بهم أو احتقار قدراتهم أمام الآخرين.',
      'التهديد أو الإجبار أو العقاب بالصمت الطويل.',
      'الوعد ثم الإخلاف، فالثقة تُبنى بالوفاء.',
    ],
    closing: 'الرفق بالصغير غرسٌ يُثمر إنسانًا واثقًا.',
  ),
  Guide(
    id: 'sincere',
    title: 'مع من أخلص لك',
    subtitle: 'أمانةٌ بلا تلاعب',
    icon: Icons.handshake_rounded,
    summary:
        'الإخلاص نعمة لا تُشترى. من أخلص لك ينتظر أمانًا لا استغلالًا، وصدقًا لا تلاعبًا.',
    practices: [
      'احفظ سره وغيابه كما تحفظ حضورك أمامه.',
      'كن صريحًا في الخلاف، فالحوار أصدق من المناورة.',
      'اشكر خيره واذكره بالخير في غيابه.',
      'اسأله عن حاله لا عن حاجتك فقط.',
    ],
    cautions: [
      'التلاعب بمشاعره أو استغلال طيبته لتحقيق مصلحة.',
      'اختبار ولائه باستمرار أو معاقبته بالصمت.',
      'نقل حديثه أو استخدام ضعفه ضده.',
    ],
    closing: 'القلب الذي أخلص لك ليس ملكًا، بل أمانة.',
  ),
  Guide(
    id: 'partner',
    title: 'مع الحبيب',
    subtitle: 'حبٌ بلا خيانة',
    icon: Icons.favorite_rounded,
    summary:
        'الحب الصادق يحترم ولا يملك. والوفاء أن تبقى الأمانة نفسها في الحضور والغياب.',
    practices: [
      'احترم حدود العلاقة وخصوصية من تحب.',
      'ابقَ وفيًا في الغياب كما أنت في الحضور.',
      'أصلح الخلاف بالحوار الواضح لا بالعقاب الصامت.',
      'قل أحبك بفعل هادئ، وقدّر ما يفعله من أجلك.',
    ],
    cautions: [
      'الخيانة أو اللعب بالمشاعر أو التهديد بالهجر.',
      'الغيرة التي تتحول إلى رقابة وتفتيش.',
      'إخفاء ما يخدش الثقة أو تبرير الخطأ بالكذب.',
    ],
    closing: 'من أحبك بصدق لا يحتاج منك إلى أقنعة.',
  ),
];

const List<Scenario> scenarios = [
  Scenario(
    id: 'secret',
    question: 'أخبرك صديق مخلص بسرّ يؤلمه وطلب ألا تخبر به أحدًا. ماذا تفعل؟',
    options: [
      ScenarioOption(
        text: 'أحفظ سره وأطمئنه أنه في أمان.',
        isBest: true,
        feedback:
            'هذا هو التصرف الأصدق. حفظ السر أول صور الأمانة، وطمأنة القلب جزء من الوفاء.',
      ),
      ScenarioOption(
        text: 'أخبر صديقًا مشتركًا ليواسيه بدلًا مني.',
        isBest: false,
        feedback:
            'السر أمانة حتى لو كان البوح بدافع الحرص. إن أردت مساعدته فشجعه على طلب الدعم بنفسه.',
      ),
      ScenarioOption(
        text: 'أذكّره بالسر أمام الجميع إذا غضبت منه.',
        isBest: false,
        feedback:
            'استخدام السر سلاحًا في الخلاف تلاعبٌ بالثقة، والوفاء لا يتغير مع الغضب.',
      ),
    ],
  ),
  Scenario(
    id: 'need',
    question:
        'من أخلص لك يمر بضيق مادي، وأنت تستطيع مساعدته بشرط أن يطيع رأيك في كل شيء. ما الأصدق؟',
    options: [
      ScenarioOption(
        text: 'أساعده دون شروط وأحترم قراره.',
        isBest: true,
        feedback:
            'أحسنت. المساعدة الكريمة لا تشتري الولاء ولا تسلب صاحبها كرامته.',
      ),
      ScenarioOption(
        text: 'أساعده لكن أذكّره دائمًا بأنه مدين لي.',
        isBest: false,
        feedback:
            'المساعدة التي تتحول إلى منّة تكسر الكرامة. أعطِ بلا مقابل أو لا تجعل العطاء قيدًا.',
      ),
      ScenarioOption(
        text: 'أستغل حاجته لأجعله يفعل ما أريد.',
        isBest: false,
        feedback:
            'هذا تلاعب بحياة من أخلص لك. الطيبة أمانة لا تُستغل، والحاجة لا تبرر التحكم.',
      ),
    ],
  ),
  Scenario(
    id: 'anger',
    question:
        'جرحك حبيبك في خلاف، وفكرت في الرد بمحادثة قديمة أو التلويح بالهجر لإخافته. ما الأوفق؟',
    options: [
      ScenarioOption(
        text: 'أهدأ ثم أتحدث بما أزعجني بوضوح.',
        isBest: true,
        feedback:
            'هذا هو التصرف الأصدق. الحوار الصريح الهادئ يحمي الحب، أما التهديد فيطعنه.',
      ),
      ScenarioOption(
        text: 'ألوّح بالهجر حتى يشعر بالذنب.',
        isBest: false,
        feedback:
            'التهديد بالهجر تلاعب بالمشاعر، لا علاج للخلاف. قل ما تشعر به دون سلاح.',
      ),
      ScenarioOption(
        text: 'أفتش هاتفه لأتأكد أنه لم يخنني.',
        isBest: false,
        feedback:
            'الرقابة لا تصنع ثقة. الوفاء يُبنى بالاحترام والصراحة لا بالتفتيش.',
      ),
    ],
  ),
  Scenario(
    id: 'trust',
    question:
        'سافر حبيبك وترك لك أمانة، فوجدت فرصة لتحقيق مصلحتك على حسابه. ما تصرف القلب الأمين؟',
    options: [
      ScenarioOption(
        text: 'أحفظ الأمانة كما لو كان حاضرًا.',
        isBest: true,
        feedback:
            'أحسنت. الأمانة لا تتغير بغياب صاحبها، وهذه هي الخيانة التي لا تُرى.',
      ),
      ScenarioOption(
        text: 'أستفيد منها ما دام لن يعلم.',
        isBest: false,
        feedback:
            'الأمانة لا تتغير بغياب صاحبها، والخيانة تبدأ من استصغار ما لا يُرى.',
      ),
      ScenarioOption(
        text: 'أتصرف فيها ثم أعتذر إن اكتشف.',
        isBest: false,
        feedback:
            'الاعتذار بعد التصرف لا يمحو خيانة الثقة. من أخلص لك يستحق أن يأمنك في الغياب.',
      ),
    ],
  ),
];

PhraseCategory categoryById(String id) {
  return phraseCategories.firstWhere((category) => category.id == id);
}

Guide guideById(String id) {
  return guides.firstWhere((guide) => guide.id == id);
}
