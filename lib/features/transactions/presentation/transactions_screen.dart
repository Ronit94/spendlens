import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;

import '../../../data/database/app_database.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  DateTime? _selectedDate;
  bool _seeding = true;

  @override
  void initState() {
    super.initState();
    _seedTransactions();
    _searchController.addListener(() => setState(() {}));
  }

  Future<void> _seedTransactions() async {
    final db = ref.read(appDatabaseProvider);
    final existing = await db.getAllTransactions();
    if (existing.isEmpty) {
      final augustFirst = DateTime(2025, 8, 1);
      final augustLast = DateTime(2025, 7, 31);
      await db.insertTransactionsBatch([
        _entry(
          'Grocery',
          'Foods',
          1000,
          TransactionType.debit,
          augustFirst,
          'Fresh Market',
        ),
        _entry(
          'Education',
          'Class Fees',
          1200,
          TransactionType.debit,
          augustFirst,
          'City Academy',
        ),
        _entry(
          'Bills',
          'Internet',
          1000,
          TransactionType.debit,
          augustFirst,
          'FiberNet',
        ),
        _entry(
          'Salary',
          'Monthly salary',
          15000,
          TransactionType.credit,
          augustFirst,
          'Acme Corp',
        ),
        _entry(
          'Invest',
          'Stocks sell',
          1000,
          TransactionType.credit,
          augustFirst,
          'Brokerage',
        ),
        _entry(
          'Food',
          'Bun',
          500,
          TransactionType.debit,
          augustFirst,
          'Bakery House',
        ),
        _entry(
          'Shopping',
          'Clothes',
          2000,
          TransactionType.debit,
          augustFirst,
          'Urban Outfitters',
        ),
        _entry(
          'Loan',
          'Personal loan',
          2000,
          TransactionType.debit,
          augustLast,
          'Bank transfer',
        ),
      ]);
    }
    if (mounted) setState(() => _seeding = false);
  }

  TransactionsCompanion _entry(
    String merchant,
    String category,
    int amountPaise,
    TransactionType type,
    DateTime date,
    String description,
  ) {
    return TransactionsCompanion.insert(
      accountId: 'Main account',
      transactionDate: date.add(
        Duration(hours: 13 + amountPaise % 10, minutes: amountPaise % 60),
      ),
      description: description,
      merchant: Value(merchant),
      amountPaise: amountPaise,
      transactionType: type,
      categoryId: Value(category),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Transactions',
          style: TextStyle(
            color: Color(0xFF5A0BC4),
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF33134F)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: StreamBuilder<List<Transaction>>(
        stream: db.watchAllTransactions(),
        builder: (context, snapshot) {
          if (_seeding || !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6614D9)),
            );
          }
          final filtered = _filter(snapshot.data!);
          return Column(
            children: [
              _buildSearchBar(),
              const SizedBox(height: 18),
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmptyState()
                    : _buildTransactionList(filtered),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    final active = _selectedDate != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search transactions',
                hintStyle: const TextStyle(
                  color: Color(0xFF96909A),
                  fontSize: 16,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF6414D3),
                  size: 26,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _searchController.clear,
                      ),
                filled: true,
                fillColor: const Color(0xFFF7F4F8),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: const BorderSide(
                    color: Color(0xFFDCCCF5),
                    width: 2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: const BorderSide(
                    color: Color(0xFFDCCCF5),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: const BorderSide(
                    color: Color(0xFF8F54E7),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: active ? const Color(0xFF7D2DDD) : const Color(0xFFE2D1FF),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Filter by date',
              onPressed: _pickDate,
              icon: Icon(
                Icons.filter_alt_rounded,
                color: active ? Colors.white : const Color(0xFF5D12C8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Transaction> _filter(List<Transaction> transactions) {
    final query = _searchController.text.trim().toLowerCase();
    return transactions.where((transaction) {
      final matchesSearch =
          query.isEmpty ||
          [
            transaction.merchant,
            transaction.description,
            transaction.categoryId,
            transaction.accountId,
          ].whereType<String>().any(
            (value) => value.toLowerCase().contains(query),
          );
      final matchesDate =
          _selectedDate == null ||
          _sameDay(transaction.transactionDate, _selectedDate!);
      return matchesSearch && matchesDate;
    }).toList();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026, 12, 31),
      initialDate: _selectedDate ?? DateTime(2025, 8, 1),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6614D9)),
        ),
        child: child!,
      ),
    );
    if (!mounted) return;
    setState(() => _selectedDate = picked);
  }

  Widget _buildTransactionList(List<Transaction> transactions) {
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in transactions) {
      final day = DateTime(
        transaction.transactionDate.year,
        transaction.transactionDate.month,
        transaction.transactionDate.day,
      );
      groups.putIfAbsent(day, () => []).add(transaction);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final items = groups[day]!;
        final total = items.fold<int>(
          0,
          (sum, item) =>
              sum +
              (item.transactionType == TransactionType.debit
                  ? -item.amountPaise
                  : item.amountPaise),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 28, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(day),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D1720),
                    ),
                  ),
                  Text(
                    _formatMoney(total),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: total >= 0
                          ? const Color(0xFF258C43)
                          : const Color(0xFFDB3A3A),
                    ),
                  ),
                ],
              ),
            ),
            ...items.map(_buildTransactionTile),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    final positive = transaction.transactionType != TransactionType.debit;
    final color = _categoryColor(transaction.categoryId);
    return InkWell(
      onTap: () => _showDetails(transaction),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE9DDEB))),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _categoryIcon(transaction.categoryId),
                color: color,
                size: 19,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.merchant ?? transaction.description,
                    style: const TextStyle(
                      color: Color(0xFF171318),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.categoryId ?? 'Uncategorized',
                    style: const TextStyle(
                      color: Color(0xFF9C959E),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${positive ? '+' : '-'}${transaction.formattedAmount}',
                  style: TextStyle(
                    color: positive
                        ? const Color(0xFF358C47)
                        : const Color(0xFFD83D3D),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTime(transaction.transactionDate),
                  style: const TextStyle(
                    color: Color(0xFF9C959E),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(Transaction transaction) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TransactionDetails(transaction: transaction),
    );
  }

  Widget _buildEmptyState() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.search_off_rounded, color: Color(0xFFB39ACB), size: 52),
        SizedBox(height: 10),
        Text(
          'No transactions found',
          style: TextStyle(
            color: Color(0xFF5F5265),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  String _formatDate(DateTime date) =>
      '${_month(date.month)}, ${date.day.toString().padLeft(2, '0')} ${date.year}';
  String _formatTime(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  String _formatMoney(int paise) =>
      '${paise >= 0 ? '+' : '-'}₹${(paise.abs() / 100).toStringAsFixed(2)}';
  String _month(int month) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];

  IconData _categoryIcon(String? category) => switch (category?.toLowerCase()) {
    'foods' => Icons.shopping_basket_rounded,
    'class fees' => Icons.menu_book_rounded,
    'internet' => Icons.receipt_long_rounded,
    'monthly salary' => Icons.attach_money_rounded,
    'stocks sell' => Icons.spa_rounded,
    'bun' => Icons.restaurant_rounded,
    'clothes' => Icons.shopping_bag_rounded,
    'personal loan' => Icons.percent_rounded,
    _ => Icons.receipt_long_rounded,
  };
  Color _categoryColor(String? category) => switch (category?.toLowerCase()) {
    'foods' => const Color(0xFF18C9D1),
    'class fees' => const Color(0xFFF47BBF),
    'internet' => const Color(0xFF7027D7),
    'monthly salary' => const Color(0xFF43C95A),
    'stocks sell' => const Color(0xFF5BCB64),
    'bun' => const Color(0xFFF2744C),
    'clothes' => const Color(0xFFB74ED8),
    'personal loan' => const Color(0xFF8E4DD9),
    _ => const Color(0xFF8E72A1),
  };
}

class _TransactionDetails extends StatelessWidget {
  final Transaction transaction;
  const _TransactionDetails({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final positive = transaction.transactionType != TransactionType.debit;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0D9E3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transaction details',
                  style: TextStyle(
                    color: Color(0xFF25152D),
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${positive ? '+' : '-'}${transaction.formattedAmount}',
                  style: TextStyle(
                    color: positive
                        ? const Color(0xFF358C47)
                        : const Color(0xFFD83D3D),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _detail(
              'Date',
              '${_date(transaction.transactionDate)} at ${_time(transaction.transactionDate)}',
            ),
            _detail('Original description', transaction.description),
            _detail('Merchant', transaction.merchant ?? '—'),
            _detail('Account', transaction.accountId),
            _detail('Category', transaction.categoryId ?? 'Uncategorized'),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF958B99), fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF251B27),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';
  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
