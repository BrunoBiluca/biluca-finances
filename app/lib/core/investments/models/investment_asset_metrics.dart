import 'package:biluca_financas/core/investments/models/investment_asset.dart';

class InvestmentAssetMetrics {
  final InvestmentAsset asset;
  final double currentValue;
  final double added;
  final double removed;
  final DateTime updatedAt;
  final double proportion;
  final double periodEarnings;
  final double? growthRelation;
  final double totalIncome;
  final double? incomeToValueRatio;
  final List<double?> monthlyEarnings;
  final List<double?> monthlyReturnRates;

  const InvestmentAssetMetrics({
    required this.asset,
    required this.currentValue,
    required this.added,
    required this.removed,
    required this.updatedAt,
    required this.proportion,
    required this.periodEarnings,
    required this.growthRelation,
    required this.totalIncome,
    required this.incomeToValueRatio,
    required this.monthlyEarnings,
    required this.monthlyReturnRates,
  });
}

class InvestmentMonthAssetMetrics {
  final InvestmentAsset asset;
  final double currentValue;
  final double added;
  final double removed;
  final DateTime updatedAt;
  final double? earnings;
  final double? monthlyReturnRate;
  final double? growthRelation;
  final double income;
  final double? incomeToValueRatio;

  const InvestmentMonthAssetMetrics({
    required this.asset,
    required this.currentValue,
    required this.added,
    required this.removed,
    required this.updatedAt,
    required this.earnings,
    required this.monthlyReturnRate,
    required this.growthRelation,
    required this.income,
    required this.incomeToValueRatio,
  });
}
