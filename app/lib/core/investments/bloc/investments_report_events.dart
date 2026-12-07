import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:equatable/equatable.dart';

abstract class InvestmentsReportEvent extends Equatable {
  const InvestmentsReportEvent();

  @override
  List<Object?> get props => const [];
}

class LoadInvestmentReport extends InvestmentsReportEvent {
  const LoadInvestmentReport();
}

class ChangeInvestmentPeriod extends InvestmentsReportEvent {
  final InvestmentPeriod period;

  const ChangeInvestmentPeriod(this.period);

  @override
  List<Object?> get props => [period];
}

class SelectInvestmentMonth extends InvestmentsReportEvent {
  final DateTime month;

  const SelectInvestmentMonth(this.month);

  @override
  List<Object?> get props => [month];
}

class ClearInvestmentMonth extends InvestmentsReportEvent {
  const ClearInvestmentMonth();
}
