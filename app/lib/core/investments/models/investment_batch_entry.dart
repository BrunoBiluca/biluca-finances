import 'package:biluca_financas/core/investments/models/investment_asset.dart';

class InvestmentBatchEntry {
  final InvestmentAsset asset;
  final double? value;
  final double? added;
  final double? removed;
  final double? income;

  const InvestmentBatchEntry({
    required this.asset,
    this.value,
    this.added,
    this.removed,
    this.income,
  });

  bool get isComplete => value != null;

  bool get acceptsIncome => asset.hasIncome;

  InvestmentBatchEntry copyWith({
    double? value,
    double? added,
    double? removed,
    double? income,
  }) {
    return InvestmentBatchEntry(
      asset: asset,
      value: value ?? this.value,
      added: added ?? this.added,
      removed: removed ?? this.removed,
      income: income ?? this.income,
    );
  }
}
