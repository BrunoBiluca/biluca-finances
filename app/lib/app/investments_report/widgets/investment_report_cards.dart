import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_summary_cards.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/common/formatters/formatter.dart';
import 'package:biluca_financas/core/investments/models/investment_period_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_report.dart';
import 'package:flutter/material.dart';

List<InvestmentSummaryCardData> investmentPeriodCards(
  BuildContext context,
  InvestmentPeriodSummary summary,
) {
  final colors = context.appColors;
  final theme = Theme.of(context);

  return [
    InvestmentSummaryCardData(
      label: 'Total de patrimônio',
      value: Formatter.value(summary.totalPatrimony),
      color: theme.colorScheme.primary,
      icon: Icons.savings_outlined,
      caption: 'Última posição até o fim do período',
    ),
    InvestmentSummaryCardData(
      label: 'Total de rendimento',
      value: investmentSignedCurrency(summary.totalEarnings),
      color: _yieldColor(theme, colors, summary.totalEarnings),
      icon: Icons.trending_up,
      caption: 'Soma dos rendimentos mensais',
    ),
    InvestmentSummaryCardData(
      label: 'Relação de crescimento',
      value: investmentRelation(summary.growthRelation),
      color: _relationColor(theme, colors, summary.growthRelation),
      icon: Icons.percent,
      caption: 'Primeiro mês em relação ao último',
    ),
    InvestmentSummaryCardData(
      label: 'Média de rendimento',
      value: investmentRelation(summary.averageMonthlyRelation),
      color: _relationColor(theme, colors, summary.averageMonthlyRelation),
      icon: Icons.percent,
      caption: 'Média das relações mensais disponíveis',
    ),
    InvestmentSummaryCardData(
      label: 'Total investido',
      value: investmentCurrency(summary.invested),
      color: colors.positiveYield,
      icon: Icons.add_circle_outline,
      caption: 'Soma dos valores adicionados',
    ),
    InvestmentSummaryCardData(
      label: 'Total retirado',
      value: investmentCurrency(summary.withdrawn),
      color: colors.negativeYield,
      icon: Icons.remove_circle_outline,
      caption: 'Soma dos valores removidos',
    ),
    InvestmentSummaryCardData(
      label: 'Total de aporte',
      value: investmentSignedCurrency(summary.contribution),
      color: _yieldColor(theme, colors, summary.contribution),
      icon: Icons.account_balance_wallet_outlined,
      caption: 'Investido menos retirado',
    ),
    InvestmentSummaryCardData(
      label: 'Total de proventos',
      value: investmentCurrency(summary.income),
      color: colors.positiveYieldAlt,
      icon: Icons.payments_outlined,
      caption: 'Soma dos proventos do período',
    ),
  ];
}

List<InvestmentSummaryCardData> investmentMonthCards(
  BuildContext context,
  InvestmentMonthReport report,
) {
  final colors = context.appColors;
  final theme = Theme.of(context);
  final summary = report.summary;

  return [
    InvestmentSummaryCardData(
      label: 'Total de patrimônio',
      value: investmentCurrency(summary.totalPatrimony),
      color: theme.colorScheme.primary,
      icon: Icons.savings_outlined,
    ),
    InvestmentSummaryCardData(
      label: 'Rendimento',
      value: investmentSignedCurrency(report.snapshot.earnings),
      color: _yieldColor(theme, colors, report.snapshot.earnings ?? 0),
      icon: Icons.trending_up,
      caption: 'Patrimônio + proventos − mês anterior',
    ),
    InvestmentSummaryCardData(
      label: 'Relação com o mês anterior',
      value: investmentRelation(summary.growthRelation),
      color: _relationColor(theme, colors, summary.growthRelation),
      icon: Icons.percent,
    ),
    InvestmentSummaryCardData(
      label: 'Total investido',
      value: investmentCurrency(summary.invested),
      color: colors.positiveYield,
      icon: Icons.add_circle_outline,
    ),
    InvestmentSummaryCardData(
      label: 'Total retirado',
      value: investmentCurrency(summary.withdrawn),
      color: colors.negativeYield,
      icon: Icons.remove_circle_outline,
    ),
    InvestmentSummaryCardData(
      label: 'Total de aporte',
      value: investmentSignedCurrency(summary.contribution),
      color: _yieldColor(theme, colors, summary.contribution),
      icon: Icons.account_balance_wallet_outlined,
    ),
    InvestmentSummaryCardData(
      label: 'Total de proventos',
      value: investmentCurrency(summary.income),
      color: colors.positiveYieldAlt,
      icon: Icons.payments_outlined,
    ),
  ];
}

Color _yieldColor(ThemeData theme, AppColors colors, double value) {
  if (value == 0) return theme.colorScheme.onSurface;
  return value < 0 ? colors.negativeYield : colors.positiveYield;
}

Color _relationColor(ThemeData theme, AppColors colors, double? value) {
  if (value == null) return theme.colorScheme.onSurfaceVariant;
  return value < 0 ? colors.negativeYield : colors.positiveYield;
}
