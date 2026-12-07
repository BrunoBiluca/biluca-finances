import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_labels.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class InvestmentMonthlyChart extends StatelessWidget {
  final List<InvestmentMonthSnapshot> months;
  final DateTime? selectedMonth;
  final ValueChanged<DateTime> onSelectMonth;

  const InvestmentMonthlyChart({
    super.key,
    required this.months,
    required this.selectedMonth,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final maxTotal = months.fold<double>(
      0,
      (max, month) => month.totalGross > max ? month.totalGross : max,
    );

    return Card(
      key: const Key('monthly-evolution-chart'),
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Evolução do patrimônio mensal',
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Barras: patrimônio bruto. Valor considerado = valor − adicionado '
              '+ removido. Toque em uma '
              'barra para detalhar o mês.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            SizedBox(
              height: 260,
              child: BarChart(
                BarChartData(
                  maxY: maxTotal == 0 ? 1 : maxTotal * 1.15,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: colors.chartGridLine,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: colors.chartAxisLine),
                    ),
                  ),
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
                        reservedSize: 52,
                        getTitlesWidget: (value, meta) => Text(
                          _axisLabel(value),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= months.length) {
                            return const SizedBox.shrink();
                          }
                          final month = months[index].month;
                          final isSelected = selectedMonth != null &&
                              selectedMonth!.year == month.year &&
                              selectedMonth!.month == month.month;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              investmentShortMonthLabel(month),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : null,
                                fontWeight: isSelected ? FontWeight.bold : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) =>
                          theme.colorScheme.surfaceContainerHighest,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        if (group.x < 0 || group.x >= months.length) {
                          return null;
                        }
                        return BarTooltipItem(
                          investmentMonthTooltipLines(months[group.x])
                              .join('\n'),
                          theme.textTheme.bodySmall ?? const TextStyle(),
                        );
                      },
                    ),
                    touchCallback: (event, response) {
                      if (event is! FlTapUpEvent) return;
                      final index = response?.spot?.touchedBarGroupIndex;
                      if (index == null ||
                          index < 0 ||
                          index >= months.length) {
                        return;
                      }
                      onSelectMonth(months[index].month);
                    },
                  ),
                  barGroups: [
                    for (var index = 0; index < months.length; index++)
                      BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: months[index].totalGross,
                            width: 18,
                            borderRadius: spacing.borderRadiusSm,
                            color: _barColor(context, months[index].month),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _barColor(BuildContext context, DateTime month) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isSelected = selectedMonth != null &&
        selectedMonth!.year == month.year &&
        selectedMonth!.month == month.month;

    return isSelected ? theme.colorScheme.primary : colors.positiveYield;
  }

  String _axisLabel(double value) {
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}k';
    }
    return value.toStringAsFixed(0);
  }
}
