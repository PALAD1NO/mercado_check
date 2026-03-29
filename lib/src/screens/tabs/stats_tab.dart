import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_session.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/selectors.dart';
import '../../widgets/shopping_widgets.dart';

enum StatsView { monthly, markets }

class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  StatsView _view = StatsView.monthly;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final sessions = appState.sessions;
    final totalSpent = sessions.fold<double>(0, (sum, item) => sum + item.total);
    final averageTrip = sessions.isEmpty ? 0.0 : totalSpent / sessions.length;
    final ranking = _buildMarketRanking(sessions);
    final monthly = _buildMonthlyData(sessions);
    final categoryTotals = _buildCategoryTotals(sessions);

    return pageScaffold(
      children: [
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Visao geral das compras',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E2620),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Acompanhe total gasto, quantidade de compras e ticket medio.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: Color(0xFF667066),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const CountrySelector(),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.trending_up_rounded,
                      value: totalSpent.toStringAsFixed(0),
                      label: 'Total gasto',
                      color: const Color(0xFFEAF0E2),
                      foreground: const Color(0xFF1F7A31),
                      prefix: appState.currencySymbol,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.calendar_month_rounded,
                      value: '${sessions.length}',
                      label: 'Compras',
                      color: const Color(0xFFF1F4EA),
                      foreground: const Color(0xFF556B78),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.storefront_rounded,
                      value: averageTrip.toStringAsFixed(0),
                      label: 'Media/ida',
                      color: const Color(0xFFE8EFE8),
                      foreground: const Color(0xFF226E2C),
                      prefix: appState.currencySymbol,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              Expanded(
                child: _ToggleButton(
                  label: 'Por Mes',
                  selected: _view == StatsView.monthly,
                  onTap: () => setState(() => _view = StatsView.monthly),
                ),
              ),
              Expanded(
                child: _ToggleButton(
                  label: 'Por Mercado',
                  selected: _view == StatsView.markets,
                  onTap: () => setState(() => _view = StatsView.markets),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (sessions.isEmpty)
          const EmptyState(
            icon: Icons.bar_chart_rounded,
            title: 'Nenhuma compra registrada ainda',
          )
        else if (_view == StatsView.monthly)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gastos mensais',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 280,
                  child: BarChart(
                    BarChartData(
                      maxY: monthly.isEmpty
                          ? 10
                          : monthly
                                  .map((item) => item.total)
                                  .reduce(max) *
                              1.25,
                      gridData: const FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: 20,
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            getTitlesWidget: (value, meta) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                '${appState.currencySymbol}${value.toInt()}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFA8A29E),
                                ),
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= monthly.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  monthly[index].label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFA8A29E),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < monthly.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: monthly[i].total,
                                width: 24,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                                gradient: const LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Color(0xFFD97706),
                                    Color(0xFFFBBF24),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ranking de mercados por gasto total',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < ranking.length; i++) ...[
                  _MarketBar(
                    index: i,
                    label: ranking[i].marketName,
                    value: ranking[i].total,
                    maxValue: ranking.first.total,
                    symbol: appState.currencySymbol,
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Valores por categoria',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < categoryTotals.length; i++) ...[
                  _CategoryTotalTile(
                    category: categoryTotals[i].category,
                    total: categoryTotals[i].total,
                    maxValue: categoryTotals.first.total,
                    symbol: appState.currencySymbol,
                  ),
                  if (i != categoryTotals.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.foreground,
    this.prefix,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color foreground;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: foreground),
          ),
          const SizedBox(height: 12),
          Text(
            prefix == null ? value : '$prefix $value',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2620),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7B857B),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1F7A31) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF7B857B),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarketBar extends StatelessWidget {
  const _MarketBar({
    required this.index,
    required this.label,
    required this.value,
    required this.maxValue,
    required this.symbol,
  });

  final int index;
  final String label;
  final double value;
  final double maxValue;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFC77B4A),
      const Color(0xFF7C9C8E),
      const Color(0xFF5D6D7E),
      const Color(0xFFE07B7B),
      const Color(0xFF6B8FBA),
    ];
    final percentage = maxValue <= 0 ? 0.0 : value / maxValue;

    return Column(
      children: [
        Row(
          children: [
            Text(
              '#${index + 1}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8B948B),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF263126),
                ),
              ),
            ),
            Text(
              formatCurrency(symbol, value),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E2620),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 10,
            backgroundColor: const Color(0xFFE8EDE3),
            valueColor:
                AlwaysStoppedAnimation<Color>(colors[index % colors.length]),
          ),
        ),
      ],
    );
  }
}

class _MonthlyPoint {
  const _MonthlyPoint({required this.label, required this.total});

  final String label;
  final double total;
}

class _CategoryTotal {
  const _CategoryTotal({required this.category, required this.total});

  final CategoryOption category;
  final double total;
}

class _CategoryTotalTile extends StatelessWidget {
  const _CategoryTotalTile({
    required this.category,
    required this.total,
    required this.maxValue,
    required this.symbol,
  });

  final CategoryOption category;
  final double total;
  final double maxValue;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final progress = maxValue <= 0 ? 0.0 : total / maxValue;

    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: category.backgroundColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: category.borderColor),
              ),
              child: Icon(
                category.icon,
                size: 18,
                color: category.foregroundColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF263126),
                ),
              ),
            ),
            Text(
              formatCurrency(symbol, total),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E2620),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: const Color(0xFFE8EDE3),
            valueColor: AlwaysStoppedAnimation<Color>(category.foregroundColor),
          ),
        ),
      ],
    );
  }
}

List<_MonthlyPoint> _buildMonthlyData(List<ShoppingSession> sessions) {
  final formatter = DateFormat('MMM/yy', 'pt_BR');
  final monthlyMap = <String, double>{};
  final orderedDates = <String, DateTime>{};

  for (final session in sessions) {
    final key = formatter.format(session.date);
    monthlyMap[key] = (monthlyMap[key] ?? 0) + session.total;
    orderedDates[key] = DateTime(session.date.year, session.date.month);
  }

  final entries = monthlyMap.entries.toList()
    ..sort(
      (a, b) => orderedDates[a.key]!.compareTo(orderedDates[b.key]!),
    );

  return entries
      .map((entry) => _MonthlyPoint(label: entry.key, total: entry.value))
      .toList();
}

List<({String marketName, double total})> _buildMarketRanking(
  List<ShoppingSession> sessions,
) {
  final totals = <String, double>{};
  for (final session in sessions) {
    totals[session.marketName] = (totals[session.marketName] ?? 0) + session.total;
  }

  final ranking = totals.entries
      .map((entry) => (marketName: entry.key, total: entry.value))
      .toList()
    ..sort((a, b) => b.total.compareTo(a.total));
  return ranking;
}

List<_CategoryTotal> _buildCategoryTotals(List<ShoppingSession> sessions) {
  final totals = <String, double>{};

  for (final session in sessions) {
    for (final item in session.items) {
      totals[item.category] =
          (totals[item.category] ?? 0) + (item.price * item.quantity);
    }
  }

  final ranking = totals.entries
      .map(
        (entry) => _CategoryTotal(
          category: categoryById(entry.key),
          total: entry.value,
        ),
      )
      .toList()
    ..sort((a, b) => b.total.compareTo(a.total));

  return ranking;
}
