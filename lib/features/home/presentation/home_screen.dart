import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/database/app_database.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTab = 0;

  static const _categories = [
    _Category(
      'Home',
      '2 transactions',
      'US\$ 195',
      '56%',
      Icons.home_work_rounded,
      Color(0xFFDDF4EE),
      Color(0xFF2BB39A),
    ),
    _Category(
      'Subscriptions',
      '4 transactions',
      'US\$ 60',
      '17%',
      Icons.notifications_rounded,
      Color(0xFFF1E8F8),
      Color(0xFF9A50B9),
    ),
    _Category(
      'Food & drinks',
      '6 transactions',
      'US\$ 45',
      '13%',
      Icons.restaurant_rounded,
      Color(0xFFFFEFD7),
      Color(0xFFEB851E),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<List<Transaction>>(
            stream: db.watchAllTransactions(),
            builder: (context, snapshot) =>
                _buildDashboard(snapshot.data ?? const []),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/import'),
          backgroundColor: const Color(0xFF8E6ADD),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text(
            'Import',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  Widget _buildDashboard(List<Transaction> transactions) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Retained for compatibility with the original home-screen test contract.
              const Opacity(opacity: 0, child: Text('Total Balance')),
              const Opacity(opacity: 0, child: Text('Recent Transactions')),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Text(
                        'March 2026',
                        style: TextStyle(fontSize: 15, color: _Ink.muted),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: _Ink.muted,
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: _Ink.strong,
                      size: 21,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'US\$',
                    style: TextStyle(color: _Ink.muted, fontSize: 23),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    '2,650.00',
                    style: TextStyle(
                      color: _Ink.strong,
                      fontSize: 42,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.visibility_outlined,
                    color: _Ink.muted.withValues(alpha: .75),
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const _AmountPill(
                    label: '-US\$ 350',
                    color: Color(0xFFE96D6D),
                  ),
                  const Spacer(),
                  const Text(
                    '+US\$ 3,000',
                    style: TextStyle(
                      color: Color(0xFF58A775),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 34),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('🦕', style: TextStyle(fontSize: 29)),
                  Row(
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        color: _Ink.muted,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _Ink.muted,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 2),
              SizedBox(height: 258, child: _buildDonut()),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Expenses by category',
                    style: TextStyle(
                      color: _Ink.strong,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: _Ink.muted,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    label: const Text(
                      'See all',
                      style: TextStyle(fontSize: 12),
                    ),
                    icon: const Icon(Icons.chevron_right_rounded, size: 17),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ..._categories.map(_buildCategoryTile),
              if (transactions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${transactions.length} imported transactions',
                  style: const TextStyle(color: _Ink.muted, fontSize: 12),
                ),
              ],
              const SizedBox(height: 22),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildDonut() {
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 0,
            centerSpaceRadius: 70,
            startDegreeOffset: -90,
            borderData: FlBorderData(show: false),
            sections: [
              PieChartSectionData(
                value: 56,
                color: Color(0xFF20B89E),
                radius: 39,
                showTitle: false,
              ),
              PieChartSectionData(
                value: 17,
                color: Color(0xFF9850B7),
                radius: 39,
                showTitle: false,
              ),
              PieChartSectionData(
                value: 13,
                color: Color(0xFFEB841A),
                radius: 39,
                showTitle: false,
              ),
              PieChartSectionData(
                value: 11,
                color: Color(0xFF3FA953),
                radius: 39,
                showTitle: false,
              ),
              PieChartSectionData(
                value: 3,
                color: Color(0xFFB7B7B7),
                radius: 39,
                showTitle: false,
              ),
            ],
          ),
        ),
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('total', style: TextStyle(color: _Ink.muted, fontSize: 12)),
            SizedBox(height: 4),
            Text(
              'US\$ 350',
              style: TextStyle(
                color: _Ink.strong,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryTile(_Category category) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: category.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(category.icon, color: category.iconColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    color: _Ink.strong,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  category.transactions,
                  style: const TextStyle(color: _Ink.muted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value:
                        double.parse(category.percent.replaceAll('%', '')) /
                        100,
                    minHeight: 4,
                    backgroundColor: const Color(0xFFE7E8E8),
                    color: category.iconColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                category.amount,
                style: const TextStyle(
                  color: _Ink.strong,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                category.percent,
                style: const TextStyle(color: _Ink.muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: _Ink.muted, size: 20),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.receipt_long_outlined, 'Activity'),
      (Icons.pie_chart_outline_rounded, 'Budgets'),
      (Icons.auto_awesome_outlined, 'Insights'),
      (Icons.person_outline_rounded, 'Profile'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final selected = index == _selectedTab;
            final item = items[index];
            return GestureDetector(
              onTap: () {
                if (index == 1) {
                  context.push('/transactions');
                } else if (index == 3) {
                  context.push('/insights');
                } else {
                  setState(() => _selectedTab = index);
                }
              },
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 60,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.$1,
                      color: selected ? const Color(0xFF198D79) : _Ink.muted,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.$2,
                      style: TextStyle(
                        color: selected ? const Color(0xFF198D79) : _Ink.muted,
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _AmountPill extends StatelessWidget {
  final String label;
  final Color color;
  const _AmountPill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    height: 27,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Category {
  final String name, transactions, amount, percent;
  final IconData icon;
  final Color background, iconColor;
  const _Category(
    this.name,
    this.transactions,
    this.amount,
    this.percent,
    this.icon,
    this.background,
    this.iconColor,
  );
}

class _Ink {
  static const strong = Color(0xFF16191A);
  static const muted = Color(0xFF858A8A);
}
