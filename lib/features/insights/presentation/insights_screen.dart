import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  int _view = 0;

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Insights',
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
        builder: (context, snapshot) => snapshot.hasData
            ? _content(snapshot.data!)
            : const Center(
                child: CircularProgressIndicator(color: Color(0xFF6614D9)),
              ),
      ),
    );
  }

  Widget _content(List<Transaction> transactions) {
    final expenses = transactions
        .where((t) => t.transactionType == TransactionType.debit)
        .toList();
    final totals = <String, int>{};
    for (final item in expenses) {
      final key = item.categoryId ?? 'Uncategorized';
      totals[key] = (totals[key] ?? 0) + item.amountPaise;
    }
    final categories = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = expenses.fold<int>(0, (sum, item) => sum + item.amountPaise);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
      physics: const BouncingScrollPhysics(),
      children: [
        _tabs(),
        const SizedBox(height: 12),
        Row(
          children: [
            _filter('This month'),
            _filter('All accounts'),
            _filter('Expenses'),
          ],
        ),
        const SizedBox(height: 25),
        if (_view == 0) ...[
          _totalHeader(total),
          const SizedBox(height: 20),
          _donut(categories, total),
          const SizedBox(height: 16),
          ...categories.map((e) => _categoryRow(e.key, e.value, total)),
        ] else ...[
          _trend(expenses),
          const SizedBox(height: 24),
          const Text(
            'Biggest expense categories',
            style: TextStyle(
              color: Color(0xFF211A25),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...categories
              .take(3)
              .toList()
              .asMap()
              .entries
              .map((e) => _ranked(e.key, e.value.key, e.value.value, total)),
        ],
        const SizedBox(height: 26),
        _opportunities(categories, total),
      ],
    );
  }

  Widget _tabs() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        _tab('By category', 0),
        _tab('Trends', 1),
        _tab('Net income', 2),
        _tab('Balance', 3),
      ],
    ),
  );

  Widget _tab(String label, int index) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _view == index,
      onSelected: (_) => setState(() => _view = index),
      selectedColor: const Color(0xFFE9E0F7),
      backgroundColor: const Color(0xFFF1F0F2),
      labelStyle: TextStyle(
        color: _view == index
            ? const Color(0xFF24182F)
            : const Color(0xFF97929B),
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );

  Widget _filter(String label) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 7),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F0F2),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF28222B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            Icons.unfold_more_rounded,
            size: 17,
            color: Color(0xFF6F6675),
          ),
        ],
      ),
    ),
  );

  Widget _totalHeader(int total) => Column(
    children: [
      const Text(
        'Total spending',
        style: TextStyle(
          color: Color(0xFF26212A),
          fontSize: 21,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        _money(total),
        style: const TextStyle(
          color: Color(0xFF18141D),
          fontSize: 42,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
        ),
      ),
    ],
  );

  Widget _donut(List<MapEntry<String, int>> categories, int total) {
    final colors = [
      const Color(0xFFA94BD4),
      const Color(0xFF5750D6),
      const Color(0xFF1677E8),
      const Color(0xFFFFC20E),
      const Color(0xFFFF8B00),
      const Color(0xFFE94382),
    ];
    final sections = categories
        .asMap()
        .entries
        .map(
          (e) => PieChartSectionData(
            value: e.value.value.toDouble(),
            color: colors[e.key % colors.length],
            radius: 33,
            showTitle: false,
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
        )
        .toList();
    return SizedBox(
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 67,
              sections: sections,
              borderData: FlBorderData(show: false),
            ),
          ),
          if (categories.isNotEmpty)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _icon(categories.first.key),
                  color: colors.first,
                  size: 28,
                ),
                const SizedBox(height: 5),
                Text(
                  categories.first.key,
                  style: const TextStyle(
                    color: Color(0xFF28212D),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  total == 0
                      ? '0%'
                      : '${(categories.first.value / total * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFF1B1620),
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _categoryRow(String category, int amount, int total) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        _iconBox(category),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            category,
            style: const TextStyle(
              color: Color(0xFF28212D),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          total == 0 ? '0%' : '${(amount / total * 100).round()}%',
          style: const TextStyle(color: Color(0xFF948A98), fontSize: 15),
        ),
        const SizedBox(width: 20),
        Text(
          _money(amount),
          style: const TextStyle(
            color: Color(0xFF1B1620),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _iconBox(String category) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: _color(category).withValues(alpha: .15),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Icon(_icon(category), size: 19, color: _color(category)),
  );

  Widget _trend(List<Transaction> expenses) {
    final weekly = List<double>.filled(4, 0);
    for (final item in expenses) {
      final index = ((item.transactionDate.day - 1) ~/ 8).clamp(0, 3);
      weekly[index] += item.amountPaise / 100;
    }
    final maxY = (weekly.fold<double>(0, (a, b) => a > b ? a : b) * 1.3)
        .clamp(10, double.infinity)
        .toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending trend',
            style: TextStyle(
              color: Color(0xFF211A25),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Weekly spending this month',
            style: TextStyle(color: Color(0xFF8C8291), fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Text(
                        'W${value.toInt() + 1}',
                        style: const TextStyle(
                          color: Color(0xFF8C8291),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: weekly
                    .asMap()
                    .entries
                    .map(
                      (e) => BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value,
                            width: 28,
                            borderRadius: BorderRadius.circular(6),
                            color: const Color(0xFF9144C8),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ranked(int rank, String category, int amount, int total) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      children: [
        Text(
          ['1st', '2nd', '3rd'][rank],
          style: const TextStyle(
            color: Color(0xFF9B4BD1),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            category,
            style: const TextStyle(
              color: Color(0xFF29212D),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          total == 0 ? '0%' : '${(amount / total * 100).round()}%',
          style: const TextStyle(color: Color(0xFF948A98)),
        ),
        const SizedBox(width: 15),
        Text(
          _money(amount),
          style: const TextStyle(
            color: Color(0xFF211A25),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _opportunities(List<MapEntry<String, int>> categories, int total) {
    final top = categories.isEmpty ? null : categories.first;
    final title = top == null
        ? 'Review your first transaction'
        : 'Review ${top.key.toLowerCase()} spending';
    final message = top == null
        ? 'Add a few transactions to unlock saving opportunities.'
        : 'Your largest category is ${total == 0 ? 0 : (top.value / total * 100).round()}% of spending. Reviewing it could reveal an easy saving opportunity.';
    /*
    return Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFF1E7FA), borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Row(children: [Icon(Icons.auto_awesome_rounded, color: Color(0xFF9144C8), size: 22), SizedBox(width: 8), Text('Opportunities to save', style: TextStyle(color: Color(0xFF3B1C54), fontSize: 19, fontWeight: FontWeight.w700))]), const SizedBox(height: 16), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF9144C8), size: 20)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Color(0xFF34233D), fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(message, style: const TextStyle(color: Color(0xFF75627D), fontSize: 13, height: 1.35))]))])])));
  }

    */
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E7FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Opportunities to save',
            style: TextStyle(
              color: Color(0xFF3B1C54),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF34233D),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(
              color: Color(0xFF75627D),
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  String _money(int paise) => '₹${(paise / 100).toStringAsFixed(0)}';
  IconData _icon(String category) => switch (category.toLowerCase()) {
    'foods' => Icons.shopping_basket_rounded,
    'class fees' => Icons.menu_book_rounded,
    'internet' => Icons.receipt_long_rounded,
    'bun' => Icons.restaurant_rounded,
    'clothes' => Icons.shopping_bag_rounded,
    'personal loan' => Icons.percent_rounded,
    _ => Icons.home_work_rounded,
  };
  Color _color(String category) => switch (category.toLowerCase()) {
    'foods' => const Color(0xFF16B7C2),
    'class fees' => const Color(0xFFE85BAA),
    'internet' => const Color(0xFF6725C6),
    'bun' => const Color(0xFFE96F45),
    'clothes' => const Color(0xFFAF49D1),
    'personal loan' => const Color(0xFF8143D1),
    _ => const Color(0xFFA94BD4),
  };
}
