import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';

class InvestmentAssetSummary {
  final InvestmentAsset asset;
  final InvestmentCategory? category;
  final InvestmentEntry? lastEntry;
  final double? last1MonthEarnings;
  final double? last3MonthsEarnings;
  final double? last12MonthsEarnings;

  const InvestmentAssetSummary({
    required this.asset,
    required this.category,
    required this.lastEntry,
    required this.last1MonthEarnings,
    required this.last3MonthsEarnings,
    required this.last12MonthsEarnings,
  });

  bool get hasEntries => lastEntry != null;

  double? get currentValue => lastEntry?.value;
}
