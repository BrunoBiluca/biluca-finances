import 'package:biluca_financas/app/investments_report/widgets/investment_labels.dart';
import 'package:biluca_financas/common/formatters/formatter.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';

String investmentSignedCurrency(double? value) =>
    value == null ? '—' : Formatter.signedValue(value);

String investmentCurrency(double? value) =>
    value == null ? '—' : Formatter.value(value);

String investmentRelation(double? relation) {
  if (relation == null) return '—';
  if (!relation.isFinite) return '?';

  final sign = relation > 0
      ? '+'
      : relation < 0
          ? '-'
          : '';
  return '$sign${Formatter.percent(relation.abs())}%';
}

String investmentRatio(double? ratio) =>
    ratio == null ? '—' : '${Formatter.percent(ratio)}%';

String investmentDate(DateTime date) => Formatter.date(date);

const String investmentEmptyValue = '—';

List<String> investmentMonthTooltipLines(InvestmentMonthSnapshot snapshot) {
  return [
    investmentMonthLabel(snapshot.month),
    'Patrimônio total: ${Formatter.value(snapshot.totalGross)}',
    if (snapshot.previousRelation != null)
      'Relação: ${investmentRelation(snapshot.previousRelation)}',
    if (snapshot.earnings != null)
      'Rendimento: ${Formatter.signedValue(snapshot.earnings!)}',
  ];
}
