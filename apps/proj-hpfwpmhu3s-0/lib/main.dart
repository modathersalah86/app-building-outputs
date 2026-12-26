import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

void main() {
  runApp(const TasksApp());
}

/// A single in-memory task.
class TaskItem {
  TaskItem({required this.id, required this.title, this.done = false});

  final int id;
  final String title;
  bool done;
}

class TasksApp extends StatelessWidget {
  const TasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مهامي',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const TasksPage(),
    );
  }
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final List<TaskItem> _tasks = <TaskItem>[];
  int _nextId = 1;

  int get _doneCount => _tasks.where((TaskItem t) => t.done).length;

  void _toggle(TaskItem task) {
    setState(() => task.done = !task.done);
  }

  void _delete(TaskItem task) {
    final int index = _tasks.indexOf(task);
    if (index < 0) return;
    setState(() => _tasks.removeAt(index));

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'حُذفت «${task.title}»',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            if (!mounted) return;
            if (_tasks.any((TaskItem t) => t.id == task.id)) return;
            final int at = index <= _tasks.length ? index : _tasks.length;
            setState(() => _tasks.insert(at, task));
          },
        ),
      ),
    );
  }

  Future<void> _openAddSheet() async {
    final String? title = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) => const _AddTaskSheet(),
    );
    if (title == null || !mounted) return;
    setState(() {
      _tasks.insert(0, TaskItem(id: _nextId++, title: title));
    });
  }

  String _summary(int total, int done) {
    final int remaining = total - done;
    if (remaining == 0) return 'أنجزت جميع المهام';
    if (remaining == 1) return 'بقيت مهمة واحدة من $total';
    if (remaining == 2) return 'بقيت مهمتان من $total';
    if (remaining <= 10) return 'بقيت $remaining مهام من $total';
    return 'بقي $remaining مهمة من $total';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors colors = AppColors.of(context);
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;
    final Duration motion =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);
    final bool hasTasks = _tasks.isNotEmpty;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        tooltip: 'إضافة مهمة جديدة',
        icon: const Icon(Icons.add_rounded),
        label: const Text('مهمة جديدة'),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('مهامي', style: theme.textTheme.headlineMedium),
                  AnimatedSize(
                    duration: motion,
                    curve: Curves.easeOut,
                    alignment: AlignmentDirectional.topStart,
                    child: hasTasks
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _summary(_tasks.length, _doneCount),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: colors.muted),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: motion,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: hasTasks
                    ? _buildList(context, colors, motion)
                    : _buildEmpty(context, colors),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, AppColors colors, Duration motion) {
    return ListView.separated(
      key: const ValueKey<String>('task-list'),
      padding: const EdgeInsets.only(top: 8, bottom: 112),
      itemCount: _tasks.length,
      separatorBuilder: (BuildContext context, int index) {
        return Padding(
          padding: const EdgeInsetsDirectional.only(start: 68, end: 24),
          child: Divider(height: 1, thickness: 1, color: colors.divider),
        );
      },
      itemBuilder: (BuildContext context, int index) {
        final TaskItem task = _tasks[index];
        return _TaskTile(
          key: ValueKey<int>(task.id),
          task: task,
          motion: motion,
          onToggle: () => _toggle(task),
          onDelete: () => _delete(task),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, AppColors colors) {
    final ThemeData theme = Theme.of(context);
    return LayoutBuilder(
      key: const ValueKey<String>('empty-state'),
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minHeight = math.max(0, constraints.maxHeight - 128);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 8, 32, 120),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 44,
                    color: colors.muted.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'لا توجد مهام بعد',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'ابدأ بإضافة مهمتك الأولى من زر «مهمة جديدة» بالأسفل.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: colors.muted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    super.key,
    required this.task,
    required this.motion,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskItem task;
  final Duration motion;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors colors = AppColors.of(context);
    final TextStyle titleStyle =
        (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
      color: task.done ? colors.muted : colors.ink,
      decoration: task.done ? TextDecoration.lineThrough : TextDecoration.none,
      decorationColor: colors.muted,
      decorationThickness: 1.2,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: motion,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: task.done,
              onChanged: (_) => onToggle(),
              semanticLabel: task.done
                  ? 'إلغاء إكمال ${task.title}'
                  : 'تحديد ${task.title} كمكتملة',
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: AnimatedDefaultTextStyle(
                  duration: motion,
                  curve: Curves.easeOut,
                  style: titleStyle,
                  child: Text(
                    task.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: onDelete,
              tooltip: 'حذف المهمة',
              icon: const Icon(Icons.delete_outline_rounded, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final bool canSubmit = _controller.text.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() => _canSubmit = canSubmit);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String title = _controller.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors colors = AppColors.of(context);
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('مهمة جديدة', style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'اكتب عنوانًا قصيرًا وواضحًا.',
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 120,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
                decoration: const InputDecoration(
                  hintText: 'ما الذي تريد إنجازه؟',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إلغاء'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: const Text('إضافة'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
