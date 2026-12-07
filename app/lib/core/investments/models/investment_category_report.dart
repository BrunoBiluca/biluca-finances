import 'package:biluca_financas/core/investments/models/investment_asset_metrics.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';

class InvestmentCategoryReport {
  final InvestmentCategory category;
  final List<InvestmentAssetMetrics> assets;

  const InvestmentCategoryReport({
    required this.category,
    required this.assets,
  });

  double get currentValue =>
      assets.fold(0, (total, asset) => total + asset.currentValue);
}

class InvestmentMonthCategoryReport {
  final InvestmentCategory category;
  final List<InvestmentMonthAssetMetrics> assets;
  final List<InvestmentMonthAssetMetrics> previousMonthAssets;

  const InvestmentMonthCategoryReport({
    required this.category,
    required this.assets,
    required this.previousMonthAssets,
  });
}
