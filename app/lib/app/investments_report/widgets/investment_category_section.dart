import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_category_charts.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_report_table.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/models/investment_category_report.dart';
import 'package:flutter/material.dart';

class InvestmentCategorySection extends StatelessWidget {
  final InvestmentCategoryReport report;
  final List<DateTime> months;

  const InvestmentCategorySection({
    super.key,
    required this.report,
    required this.months,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return Card(
      key: Key('investment-category-${report.category.id}'),
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.category.name,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                Text(
                  investmentCurrency(report.currentValue),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.lg),
            InvestmentCategoryCharts(
              categoryId: report.category.id,
              months: months,
              assets: [
                for (final asset in report.assets)
                  InvestmentCategoryChartAsset(
                    name: asset.asset.name,
                    currentValue: asset.currentValue,
                    proportion: asset.proportion,
                    monthlyReturnRates: asset.monthlyReturnRates,
                  ),
              ],
            ),
            SizedBox(height: spacing.lg),
            _periodTable(context),
          ],
        ),
      ),
    );
  }

  Widget _periodTable(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return InvestmentReportTable(
      tableKey: Key('investment-category-table-${report.category.id}'),
      headers: const [
        'Investimento',
        'Valor atual',
        'Valor adicionado',
        'Valor removido',
        'Data da atualização',
        'Proporção',
        'Rendimento no período',
        'Crescimento',
        'Proventos',
        'Provento / Valor',
      ],
      rows: [
        for (final asset in report.assets)
          [
            InvestmentReportCellData(asset.asset.name, bold: true),
            InvestmentReportCellData(investmentCurrency(asset.currentValue)),
            InvestmentReportCellData(investmentCurrency(asset.added)),
            InvestmentReportCellData(investmentCurrency(asset.removed)),
            InvestmentReportCellData(investmentDate(asset.updatedAt)),
            InvestmentReportCellData(investmentRatio(asset.proportion)),
            InvestmentReportCellData(
              investmentSignedCurrency(asset.periodEarnings),
              color: _earningsColor(theme, colors, asset.periodEarnings),
            ),
            InvestmentReportCellData(
              investmentRelation(asset.growthRelation),
              color: _relationColor(theme, colors, asset.growthRelation),
            ),
            InvestmentReportCellData(investmentCurrency(asset.totalIncome)),
            InvestmentReportCellData(
              investmentRatio(asset.incomeToValueRatio),
            ),
          ],
      ],
    );
  }

  static Color? _earningsColor(
    ThemeData theme,
    AppColors colors,
    double value,
  ) {
    if (value == 0) return theme.colorScheme.onSurfaceVariant;
    return value < 0 ? colors.negativeYield : colors.positiveYield;
  }

  static Color? _relationColor(
    ThemeData theme,
    AppColors colors,
    double? value,
  ) {
    if (value == null) return theme.colorScheme.onSurfaceVariant;
    return value < 0 ? colors.negativeYield : colors.positiveYield;
  }
}
