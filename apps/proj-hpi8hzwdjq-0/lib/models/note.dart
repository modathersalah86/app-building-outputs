import 'package:flutter/material.dart';

enum NoteTag {
  personal('شخصي', Icons.person_outline_rounded, Color(0xFFB0476A)),
  work('عمل', Icons.work_outline_rounded, Color(0xFF2563A6)),
  ideas('أفكار', Icons.lightbulb_outline_rounded, Color(0xFFB26A00)),
  tasks('مهام', Icons.check_circle_outline_rounded, Color(0xFF1F7A63));

  const NoteTag(this.label, this.icon, this.seedColor);

  final String label;
  final IconData icon;
  final Color seedColor;
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String body;
  final NoteTag tag;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  String get displayTitle {
    final trimmed = title.trim();
    return trimmed.isEmpty ? 'بدون عنوان' : trimmed;
  }

  String get preview => body.replaceAll(RegExp(r'\s+'), ' ').trim();

  Note copyWith({
    String? title,
    String? body,
    NoteTag? tag,
    bool? isFavorite,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      tag: tag ?? this.tag,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  static List<Note> samples({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      Note(
        id: 'sample-project-ideas',
        title: 'أفكار لمشروع صغير',
        body: 'تطبيق لتنظيم المهام اليومية بواجهة هادئة.\n'
            '- تذكيرات ذكية\n'
            '- وضع ليلي مريح\n'
            '- مزامنة اختيارية',
        tag: NoteTag.ideas,
        isFavorite: true,
        createdAt: base.subtract(const Duration(days: 2)),
        updatedAt: base.subtract(const Duration(minutes: 25)),
      ),
      Note(
        id: 'sample-groceries',
        title: 'قائمة مشتريات الأسبوع',
        body: 'خضار وفواكه طازجة\n'
            'قهوة\n'
            'زيت زيتون\n'
            'خبز',
        tag: NoteTag.personal,
        createdAt: base.subtract(const Duration(hours: 8)),
        updatedAt: base.subtract(const Duration(hours: 3)),
      ),
      Note(
        id: 'sample-design-meeting',
        title: 'اجتماع فريق التصميم',
        body: 'مراجعة النموذج الأولي للتطبيق.\n'
            'الاتفاق على موعد العرض النهائي وتوزيع المهام.',
        tag: NoteTag.work,
        isFavorite: true,
        createdAt: base.subtract(const Duration(days: 3)),
        updatedAt: base.subtract(const Duration(days: 1, hours: 2)),
      ),
      Note(
        id: 'sample-sport-plan',
        title: 'خطة الرياضة',
        body: 'المشي 30 دقيقة\n'
            'تمارين إطالة\n'
            'شرب ماء كافٍ',
        tag: NoteTag.tasks,
        createdAt: base.subtract(const Duration(days: 4)),
        updatedAt: base.subtract(const Duration(days: 2)),
      ),
      Note(
        id: 'sample-quote',
        title: 'اقتباس أعجبني',
        body: '«الكتابة الجيدة هي التفكير الجيد الذي يمكن للآخرين رؤيته.»',
        tag: NoteTag.ideas,
        createdAt: base.subtract(const Duration(days: 6)),
        updatedAt: base.subtract(const Duration(days: 4)),
      ),
    ];
  }
}
