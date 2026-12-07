import 'package:biluca_financas/core/investments/models/investment_batch_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:equatable/equatable.dart';

enum InvestmentsTab { all, active, discontinued }

abstract class InvestmentsControlEvent extends Equatable {
  const InvestmentsControlEvent();

  @override
  List<Object?> get props => const [];
}

class LoadInvestments extends InvestmentsControlEvent {
  const LoadInvestments();
}

class ChangeInvestmentsTab extends InvestmentsControlEvent {
  final InvestmentsTab tab;

  const ChangeInvestmentsTab(this.tab);

  @override
  List<Object?> get props => [tab];
}

class CreateInvestmentAsset extends InvestmentsControlEvent {
  final String name;
  final String categoryName;
  final DateTime? maturity;
  final bool isActive;
  final bool hasIncome;

  const CreateInvestmentAsset({
    required this.name,
    required this.categoryName,
    this.maturity,
    this.isActive = true,
    this.hasIncome = false,
  });

  @override
  List<Object?> get props =>
      [name, categoryName, maturity, isActive, hasIncome];
}

class UpdateInvestmentAsset extends InvestmentsControlEvent {
  final String assetId;
  final String name;
  final String categoryName;
  final DateTime? maturity;
  final bool isActive;
  final bool hasIncome;

  const UpdateInvestmentAsset({
    required this.assetId,
    required this.name,
    required this.categoryName,
    this.maturity,
    this.isActive = true,
    this.hasIncome = false,
  });

  @override
  List<Object?> get props => [
        assetId,
        name,
        categoryName,
        maturity,
        isActive,
        hasIncome,
      ];
}

class SaveBatchEntries extends InvestmentsControlEvent {
  final List<InvestmentBatchEntry> entries;
  final DateTime recordedAt;

  const SaveBatchEntries({required this.entries, required this.recordedAt});

  @override
  List<Object?> get props => [entries, recordedAt];
}

class AddInvestmentEntry extends InvestmentsControlEvent {
  final InvestmentEntry entry;

  const AddInvestmentEntry(this.entry);

  @override
  List<Object?> get props => [entry];
}

class UpdateInvestmentEntry extends InvestmentsControlEvent {
  final InvestmentEntry entry;

  const UpdateInvestmentEntry(this.entry);

  @override
  List<Object?> get props => [entry];
}

class DeleteInvestmentEntry extends InvestmentsControlEvent {
  final String entryId;

  const DeleteInvestmentEntry(this.entryId);

  @override
  List<Object?> get props => [entryId];
}
