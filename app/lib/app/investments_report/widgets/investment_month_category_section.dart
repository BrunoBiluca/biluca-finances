import 'package:biluca_financas/app/investments_report/widgets/investment_category_charts.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_report_table.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/models/investment_category_report.dart';
import 'package:flutter/material.dart';

class InvestmentMonthCategorySection extends StatelessWidget {
  final InvestmentMonthCategoryReport report;
  final DateTime month;

  const InvestmentMonthCategorySection({
    super.key,
    required this.report,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final totalValue = report.assets.fold<double>(
      0,
      (total, asset) => total + asset.currentValue,
    );
    final currentAssetsById = {
      for (final asset in report.assets) asset.asset.id: asset,
    };
    final previousAssetsById = {
      for (final asset in report.previousMonthAssets) asset.asset.id: asset,
    };
    final chartAssets = <InvestmentCategoryChartAsset>[
      for (final asset in report.assets)
        InvestmentCategoryChartAsset(
          name: asset.asset.name,
          currentValue: asset.currentValue,
          proportion: totalValue == 0 ? 0 : asset.currentValue / totalValue,
          monthlyReturnRates: [
            previousAssetsById[asset.asset.id]?.monthlyReturnRate,
            asset.monthlyReturnRate,
          ],
        ),
      for (final asset in report.previousMonthAssets)
        if (!currentAssetsById.containsKey(asset.asset.id))
          InvestmentCategoryChartAsset(
            name: asset.asset.name,
            currentValue: 0,
            proportion: 0,
            monthlyReturnRates: [asset.monthlyReturnRate, null],
          ),
    ];

    return Card(
      key: Key('investment-month-category-${report.category.id}'),
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              report.category.name,
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: spacing.md),
            InvestmentCategoryCharts(
              categoryId: report.category.id,
              months: [
                DateTime(month.year, month.month - 1),
                DateTime(month.year, month.month),
              ],
              assets: chartAssets,
              isMonthlySelection: true,
            ),
            SizedBox(height: spacing.lg),
            InvestmentReportTable(
              tableKey: Key('investment-month-table-${report.category.id}'),
              headers: const [
                'Investimento',
                'Valor atual',
                'Valor adicionado',
                'Valor removido',
                'Data da atualização',
                'Rendimento no mês',
                'Crescimento',
                'Proventos',
                'Provento / Valor',
              ],
              rows: [
                for (final asset in report.assets)
                  [
                    InvestmentReportCellData(asset.asset.name, bold: true),
                    InvestmentReportCellData(
                      investmentCurrency(asset.currentValue),
                    ),
                    InvestmentReportCellData(
                      investmentCurrency(asset.added),
                    ),
                    InvestmentReportCellData(
                      investmentCurrency(asset.removed),
                    ),
                    InvestmentReportCellData(
                      investmentDate(asset.updatedAt),
                    ),
                    InvestmentReportCellData(
                      investmentSignedCurrency(asset.earnings),
                      color: _color(theme, colors, asset.earnings),
                    ),
                    InvestmentReportCellData(
                      investmentRelation(asset.growthRelation),
                      color: _color(theme, colors, asset.growthRelation),
                    ),
                    InvestmentReportCellData(
                      investmentCurrency(asset.income),
                    ),
                    InvestmentReportCellData(
                      investmentRatio(asset.incomeToValueRatio),
                    ),
                  ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color? _color(ThemeData theme, AppColors colors, double? value) {
    if (value == null || value == 0) {
      return theme.colorScheme.onSurfaceVariant;
    }
    return value < 0 ? colors.negativeYield : colors.positiveYield;
  }
}
