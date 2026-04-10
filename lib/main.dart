import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '家計簿',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF7F7F5),
      ),
      home: const HomePage(),
    );
  }
}

enum EntryType { income, expense }

extension EntryTypeX on EntryType {
  String get label => switch (this) {
        EntryType.income => '収入',
        EntryType.expense => '支出',
      };

  Color get color => switch (this) {
        EntryType.income => Colors.green,
        EntryType.expense => Colors.red,
      };
}

class MoneyEntry {
  MoneyEntry({
    required this.type,
    required this.title,
    required this.amount,
    required this.createdAt,
  });

  final EntryType type;
  final String title;
  final int amount;
  final DateTime createdAt;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<MoneyEntry> _entries = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  EntryType _selectedType = EntryType.income;
  int _sharedCounter = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  int get _incomeTotal => _entries
      .where((e) => e.type == EntryType.income)
      .fold(0, (sum, e) => sum + e.amount);

  int get _expenseTotal => _entries
      .where((e) => e.type == EntryType.expense)
      .fold(0, (sum, e) => sum + e.amount);

  int get _balance => _incomeTotal - _expenseTotal;

  String _formatYen(int value) {
    final negative = value < 0;
    final digits = value.abs().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
        );
    return '${negative ? '-' : ''}¥$digits';
  }

  void _addEntry() {
    final title = _titleController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());
    if (title.isEmpty || amount == null || amount <= 0) return;

    setState(() {
      _entries.insert(
        0,
        MoneyEntry(
          type: _selectedType,
          title: title,
          amount: amount,
          createdAt: DateTime.now(),
        ),
      );
      _titleController.clear();
      _amountController.clear();
    });
  }

  void _incrementSharedCounter() {
    setState(() => _sharedCounter++);
  }

  void _removeEntry(MoneyEntry entry) {
    setState(() => _entries.remove(entry));
  }

  @override
  Widget build(BuildContext context) {
    final entries = List<MoneyEntry>.from(_entries);
    return Scaffold(
      appBar: AppBar(
        title: const Text('家計簿'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _WelcomeCard(
              sharedCounter: _sharedCounter,
              onIncomePressed: _incrementSharedCounter,
              onExpensePressed: _incrementSharedCounter,
            ),
            const SizedBox(height: 16),
            _SummaryCard(
              income: _incomeTotal,
              expense: _expenseTotal,
              balance: _balance,
              formatYen: _formatYen,
            ),
            const SizedBox(height: 16),
            _EntryFormCard(
              selectedType: _selectedType,
              onTypeChanged: (value) => setState(() => _selectedType = value),
              titleController: _titleController,
              amountController: _amountController,
              onAdd: _addEntry,
            ),
            const SizedBox(height: 16),
            _EntryListCard(
              entries: entries,
              formatYen: _formatYen,
              onDelete: _removeEntry,
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.sharedCounter,
    required this.onIncomePressed,
    required this.onExpensePressed,
  });

  final int sharedCounter;
  final VoidCallback onIncomePressed;
  final VoidCallback onExpensePressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.55),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '家計簿をはじめましょう',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '収入と支出をやさしく記録して、毎日の流れをひと目で確認できます。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              '共有カウンター: $sharedCounter回',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  onPressed: onIncomePressed,
                  child: const Text('収入を記録'),
                ),
                FilledButton.tonal(
                  onPressed: onExpensePressed,
                  child: const Text('支出を記録'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.income,
    required this.expense,
    required this.balance,
    required this.formatYen,
  });

  final int income;
  final int expense;
  final int balance;
  final String Function(int) formatYen;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('収支サマリー', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryTile(
                    label: '収入合計',
                    value: formatYen(income),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryTile(
                    label: '支出合計',
                    value: formatYen(expense),
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryTile(
              label: '残高 / 合計',
              value: formatYen(balance),
              color: Theme.of(context).colorScheme.primary,
              isWide: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
    this.isWide = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isWide ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _EntryFormCard extends StatelessWidget {
  const _EntryFormCard({
    required this.selectedType,
    required this.onTypeChanged,
    required this.titleController,
    required this.amountController,
    required this.onAdd,
  });

  final EntryType selectedType;
  final ValueChanged<EntryType> onTypeChanged;
  final TextEditingController titleController;
  final TextEditingController amountController;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('収入 / 支出の追加', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SegmentedButton<EntryType>(
              segments: const [
                ButtonSegment(value: EntryType.income, label: Text('収入')),
                ButtonSegment(value: EntryType.expense, label: Text('支出')),
              ],
              selected: {selectedType},
              onSelectionChanged: (selection) => onTypeChanged(selection.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'タイトル',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: '金額',
                prefixText: '¥ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onAdd,
                child: const Text('追加する'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryListCard extends StatelessWidget {
  const _EntryListCard({
    required this.entries,
    required this.formatYen,
    required this.onDelete,
  });

  final List<MoneyEntry> entries;
  final String Function(int) formatYen;
  final ValueChanged<MoneyEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('収支一覧', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'まだ記録がありません。上のフォームから追加してみましょう。',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.black54,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return Dismissible(
                    key: ValueKey('${entry.createdAt.microsecondsSinceEpoch}-$index'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      color: Colors.red.withOpacity(0.12),
                      child: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                    onDismissed: (_) => onDelete(entry),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: entry.type.color.withOpacity(0.12),
                        child: Icon(
                          entry.type == EntryType.income
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: entry.type.color,
                        ),
                      ),
                      title: Text(entry.title),
                      subtitle: Text('${entry.type.label} ・ ${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}'),
                      trailing: Text(
                        '${entry.type == EntryType.expense ? '-' : '+'}${formatYen(entry.amount)}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: entry.type.color,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
