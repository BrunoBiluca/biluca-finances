import 'package:biluca_financas/core/investments/models/investment_category_report.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/models/investment_period_summary.dart';

class InvestmentReport {
  final InvestmentPeriod period;
  final List<InvestmentMonthSnapshot> months;
  final InvestmentPeriodSummary summary;
  final List<InvestmentCategoryReport> categories;

  const InvestmentReport({
    required this.period,
    required this.months,
    required this.summary,
    required this.categories,
  });

  bool get isEmpty => categories.isEmpty;
}

class InvestmentMonthReport {
  final InvestmentMonthSnapshot snapshot;
  final InvestmentPeriodSummary summary;
  final List<InvestmentMonthCategoryReport> categories;

  const InvestmentMonthReport({
    required this.snapshot,
    required this.summary,
    required this.categories,
  });

  bool get isEmpty => categories.isEmpty;
}
