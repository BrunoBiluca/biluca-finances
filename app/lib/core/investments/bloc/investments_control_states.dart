import 'package:biluca_financas/core/investments/bloc/investments_control_events.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:equatable/equatable.dart';

abstract class InvestmentsControlState extends Equatable {
  final List<InvestmentAssetSummary> summaries;
  final List<InvestmentCategory> categories;
  final List<InvestmentEntry> entries;
  final InvestmentsTab tab;
  final bool isLoading;
  final bool isSaving;
  final String? failureMessage;

  const InvestmentsControlState({
    required this.summaries,
    required this.categories,
    this.entries = const [],
    this.tab = InvestmentsTab.active,
    this.isLoading = false,
    this.isSaving = false,
    this.failureMessage,
  });

  List<InvestmentAssetSummary> get visibleSummaries => switch (tab) {
        InvestmentsTab.all => summaries,
        InvestmentsTab.active =>
          summaries.where((summary) => summary.asset.isActive).toList(),
        InvestmentsTab.discontinued =>
          summaries.where((summary) => summary.asset.isDiscontinued).toList(),
      };

  List<InvestmentEntry> entriesOf(String assetId) =>
      entries.where((entry) => entry.assetId == assetId).toList();

  @override
  List<Object?> get props => [
        summaries,
        categories,
        entries,
        tab,
        isLoading,
        isSaving,
        failureMessage,
      ];
}

class InvestmentsControlInitial extends InvestmentsControlState {
  const InvestmentsControlInitial()
      : super(summaries: const [], categories: const []);
}

class InvestmentsControlChanged extends InvestmentsControlState {
  const InvestmentsControlChanged({
    required super.summaries,
    required super.categories,
    super.entries,
    super.tab,
    super.isLoading,
    super.isSaving,
    super.failureMessage,
  });
}
