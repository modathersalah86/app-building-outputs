import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseApp());
}

const _seedColor = Color(0xFF2E7D63);

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_013',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const ExpenseHomePage(),
    );
  }
}

enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFE76F51)),
  transport('Transport', Icons.directions_car_rounded, Color(0xFF2A9D8F)),
  housing('Housing', Icons.home_rounded, Color(0xFF457B9D)),
  health('Health', Icons.favorite_rounded, Color(0xFFD62828)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFF9B5DE5)),
  entertainment(
    'Entertainment',
    Icons.movie_rounded,
    Color(0xFFF4A261),
  ),
  other('Other', Icons.more_horiz_rounded, Color(0xFF6C757D));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}

class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(Expense expense) {
    _expenses.remove(expense);
    notifyListeners();
  }

  void restore(Expense expense, int index) {
    _expenses.insert(index.clamp(0, _expenses.length), expense);
    notifyListeners();
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  final ExpenseStore _store = ExpenseStore();
  ExpenseCategory? _selectedCategory;

  List<Expense> get _visibleExpenses {
    final category = _selectedCategory;
    if (category == null) {
      return _store.expenses;
    }
    return _store.expenses
        .where((expense) => expense.category == category)
        .toList();
  }

  Future<void> _openAddExpense() async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => const AddExpenseSheet(),
    );
    if (!mounted || expense == null) {
      return;
    }
    _store.add(expense);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Added "${expense.title}"')),
      );
  }

  void _removeExpense(Expense expense) {
    final index = _store.expenses.indexOf(expense);
    if (index == -1) {
      return;
    }
    _store.remove(expense);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restore(expense, index),
          ),
        ),
      );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Bound b200_013',
      applicationVersion: '1.0.0',
      applicationLegalese: 'A small expense tracker with categories.',
      children: const [
        SizedBox(height: 8),
        Text(
          'Add everyday expenses, sort them into categories, and keep an eye '
          'on where your money goes. All data stays in memory for this '
          'compact demo.',
        ),
      ],
    );
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final visibleExpenses = _visibleExpenses;
        final total = visibleExpenses.fold<double>(
          0,
          (sum, expense) => sum + expense.amount,
        );
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Tracker'),
            actions: [
              IconButton(
                tooltip: 'About',
                onPressed: _showAbout,
                icon: const Icon(Icons.info_outline_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddExpense,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
          ),
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: _SummaryCard(
                        total: total,
                        count: visibleExpenses.length,
                        category: _selectedCategory,
                      ),
                    ),
                    _CategoryFilterBar(
                      selectedCategory: _selectedCategory,
                      onSelected: (category) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: visibleExpenses.isEmpty
                          ? _EmptyState(
                              hasExpenses: _store.expenses.isNotEmpty,
                              category: _selectedCategory,
                              onAdd: _openAddExpense,
                              onShowAll: () {
                                setState(() => _selectedCategory = null);
                              },
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                              itemCount: visibleExpenses.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final expense = visibleExpenses[index];
                                return Dismissible(
                                  key: ValueKey(expense.id),
                                  direction: DismissDirection.endToStart,
                                  background: _DismissBackground(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .errorContainer,
                                    iconColor: Theme.of(context)
                                        .colorScheme
                                        .onErrorContainer,
                                  ),
                                  onDismissed: (_) => _removeExpense(expense),
                                  child: _ExpenseTile(
                                    expense: expense,
                                    onDelete: () => _removeExpense(expense),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.category,
  });

  final double total;
  final int count;
  final ExpenseCategory? category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = category == null ? 'Total spent' : '${category!.label} total';

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatMoney(total),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    count == 1 ? '1 expense' : '$count expenses',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: .8),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              category?.icon ?? Icons.account_balance_wallet_rounded,
              size: 48,
              color: scheme.onPrimaryContainer.withValues(alpha: .7),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.onSelected,
  });

  final ExpenseCategory? selectedCategory;
  final ValueChanged<ExpenseCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ChoiceChip(
            avatar: const Icon(Icons.apps_rounded, size: 18),
            label: const Text('All'),
            selected: selectedCategory == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final category in ExpenseCategory.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                avatar: Icon(category.icon, size: 18),
                label: Text(category.label),
                selected: selectedCategory == category,
                onSelected: (_) => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.onDelete});

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: .45),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        leading: CircleAvatar(
          backgroundColor: expense.category.color.withValues(alpha: .16),
          child: Icon(
            expense.category.icon,
            color: expense.category.color,
            size: 22,
          ),
        ),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${expense.category.label} · ${formatDate(expense.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatMoney(expense.amount),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            IconButton(
              tooltip: 'Delete expense',
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground({required this.color, required this.iconColor});

  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.delete_outline_rounded, color: iconColor),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasExpenses,
    required this.category,
    required this.onAdd,
    required this.onShowAll,
  });

  final bool hasExpenses;
  final ExpenseCategory? category;
  final VoidCallback onAdd;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = category != null;

    final title = !hasExpenses
        ? 'No expenses yet'
        : filtered
            ? 'No ${category!.label.toLowerCase()} expenses'
            : 'No expenses yet';
    final message = !hasExpenses
        ? 'Tap Add to record your first expense.'
        : filtered
            ? 'Try another category or add a new expense.'
            : 'Tap Add to record a new expense.';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 64,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            if (filtered)
              OutlinedButton.icon(
                onPressed: onShowAll,
                icon: const Icon(Icons.filter_alt_off_rounded),
                label: const Text('Show all'),
              )
            else
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add expense'),
              ),
          ],
        ),
      ),
    );
  }
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final amount = double.parse(_amountController.text.trim());
    Navigator.of(context).pop(
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        amount: amount,
        category: _category,
        date: DateTime(_date.year, _date.month, _date.day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New expense', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g. Coffee with friends',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: '0.00',
                  prefixText: '\$ ',
                  prefixIcon: Icon(Icons.payments_rounded),
                ),
                validator: (value) {
                  final amount = double.tryParse((value ?? '').trim());
                  if (amount == null) {
                    return 'Enter a valid amount';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than zero';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              Text('Category', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ExpenseCategory.values)
                    ChoiceChip(
                      avatar: Icon(category.icon, size: 18),
                      label: Text(category.label),
                      selected: _category == category,
                      onSelected: (_) {
                        setState(() => _category = category);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Material(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: .5),
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.calendar_today_rounded),
                  title: Text(formatDate(_date)),
                  subtitle: const Text('Expense date'),
                  trailing: const Icon(Icons.edit_calendar_rounded),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Add expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) {
  return '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';
}

String formatMoney(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final digits = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '\$${buffer.toString()}.${parts.last}';
}
