import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/models/investment_report.dart';
import 'package:equatable/equatable.dart';

abstract class InvestmentsReportState extends Equatable {
  final InvestmentPeriod period;
  final List<int> years;
  final InvestmentReport? report;
  final InvestmentMonthReport? monthReport;
  final DateTime? selectedMonth;
  final bool isLoading;
  final String? failureMessage;

  const InvestmentsReportState({
    required this.period,
    this.years = const [],
    this.report,
    this.monthReport,
    this.selectedMonth,
    this.isLoading = false,
    this.failureMessage,
  });

  bool get isMonthView => selectedMonth != null && monthReport != null;

  @override
  List<Object?> get props => [
        period,
        years,
        report,
        monthReport,
        selectedMonth,
        isLoading,
        failureMessage,
      ];
}

class InvestmentsReportInitial extends InvestmentsReportState {
  const InvestmentsReportInitial()
      : super(period: const InvestmentPeriod.last12Months());
}

class InvestmentsReportChanged extends InvestmentsReportState {
  const InvestmentsReportChanged({
    required super.period,
    super.years,
    super.report,
    super.monthReport,
    super.selectedMonth,
    super.isLoading,
    super.failureMessage,
  });
}
