import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_labels.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class InvestmentCategoryChartAsset {
  final String name;
  final double currentValue;
  final double proportion;
  final List<double?> monthlyReturnRates;

  const InvestmentCategoryChartAsset({
    required this.name,
    required this.currentValue,
    required this.proportion,
    required this.monthlyReturnRates,
  });
}

class InvestmentCategoryCharts extends StatelessWidget {
  final String categoryId;
  final List<DateTime> months;
  final List<InvestmentCategoryChartAsset> assets;
  final bool isMonthlySelection;

  const InvestmentCategoryCharts({
    super.key,
    required this.categoryId,
    required this.months,
    required this.assets,
    this.isMonthlySelection = false,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final donut = _donut(context);
        final lines = _assetLines(context);

        if (constraints.maxWidth < 900) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [donut, SizedBox(height: spacing.lg), lines],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 1, child: donut),
            SizedBox(width: spacing.lg),
            Expanded(flex: 3, child: lines),
          ],
        );
      },
    );
  }

  Widget _donut(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final positiveAssets =
        assets.where((asset) => asset.currentValue > 0).toList();

    if (positiveAssets.isEmpty) {
      final scope = isMonthlySelection ? 'neste mês.' : 'no período.';
      return Text(
        'Sem investimentos com valor $scope',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 44,
              sections: [
                for (var index = 0; index < positiveAssets.length; index++)
                  PieChartSectionData(
                    value: positiveAssets[index].currentValue,
                    color: colors.investmentSeries[
                        index % colors.investmentSeries.length],
                    radius: 34,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: spacing.sm),
        for (var index = 0; index < positiveAssets.length; index++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.investmentSeries[
                        index % colors.investmentSeries.length],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Text(
                    positiveAssets[index].name,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  investmentRatio(positiveAssets[index].proportion),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _assetLines(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final lineBarsData = <LineChartBarData>[];
    final seriesAssets = <InvestmentCategoryChartAsset>[];
    final seriesColors = <Color>[];
    var maxReturnRate = 0.0;
    final hasSingleMonthPeriod = months.length == 1;

    for (var index = 0; index < assets.length; index++) {
      final asset = assets[index];
      final color =
          colors.investmentSeries[index % colors.investmentSeries.length];
      final spots = <FlSpot>[];

      for (var monthIndex = 0;
          monthIndex < asset.monthlyReturnRates.length &&
              monthIndex < months.length;
          monthIndex++) {
        final rate = asset.monthlyReturnRates[monthIndex];
        if (rate == null) continue;

        spots.add(
          FlSpot(
            hasSingleMonthPeriod ? 0.5 : monthIndex.toDouble(),
            rate,
          ),
        );
        if (rate.abs() > maxReturnRate) maxReturnRate = rate.abs();
      }

      if (spots.isEmpty) continue;

      lineBarsData.add(
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: color,
          barWidth: 2,
          dotData: const FlDotData(show: true),
        ),
      );
      seriesAssets.add(asset);
      seriesColors.add(color);
    }

    final heading = Text(
      'Rendimento percentual mês a mês por investimento',
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );

    if (lineBarsData.isEmpty) {
      final scope = isMonthlySelection
          ? 'nestes meses.'
          : hasSingleMonthPeriod
              ? 'neste mês.'
              : 'no período.';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading,
          SizedBox(height: spacing.sm),
          Text(
            'Sem rendimento percentual disponível $scope',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    final yRange = maxReturnRate == 0 ? 0.01 : maxReturnRate * 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading,
        SizedBox(height: spacing.sm),
        SizedBox(
          height: 240,
          child: LineChart(
            key: Key('investment-category-line-chart-$categoryId'),
            LineChartData(
              minX: 0,
              maxX: hasSingleMonthPeriod ? 1 : (months.length - 1).toDouble(),
              minY: -yRange,
              maxY: yRange,
              gridData: const FlGridData(show: false),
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
                    reservedSize: 56,
                    interval: yRange / 2,
                    getTitlesWidget: (value, meta) => Text(
                      investmentRelation(value),
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 20,
                    interval: hasSingleMonthPeriod ? 0.5 : _labelInterval(),
                    getTitlesWidget: (value, meta) {
                      if (hasSingleMonthPeriod) {
                        if ((value - 0.5).abs() > 0.0001) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          investmentShortMonthLabel(months.single),
                          style: theme.textTheme.labelSmall,
                        );
                      }

                      final index = value.toInt();
                      if (index < 0 || index >= months.length) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        investmentShortMonthLabel(months[index]),
                        style: theme.textTheme.labelSmall,
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  tooltipPadding: EdgeInsets.symmetric(
                    horizontal: spacing.lg,
                    vertical: spacing.sm,
                  ),
                  tooltipBorderRadius: spacing.borderRadiusMd,
                  maxContentWidth: 200,
                  getTooltipColor: (_) =>
                      theme.colorScheme.surfaceContainerHighest,
                  getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
                    final assetIndex = spot.barIndex;
                    return LineTooltipItem(
                      '${seriesAssets[assetIndex].name}\n'
                      '${investmentRelation(spot.y)}',
                      (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: lineBarsData,
            ),
          ),
        ),
        SizedBox(height: spacing.md),
        Wrap(
          spacing: spacing.md,
          runSpacing: spacing.sm,
          children: [
            for (var index = 0; index < seriesAssets.length; index++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 3,
                    color: seriesColors[index],
                  ),
                  SizedBox(width: spacing.xs),
                  Text(
                    seriesAssets[index].name,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  double _labelInterval() {
    if (months.length <= 6) return 1;
    if (months.length <= 24) return 2;
    return (months.length / 12).ceilToDouble();
  }
}
