import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_batch_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';

abstract final class InvestmentBatchRules {
  static List<InvestmentBatchEntry> initialEntries(
    List<InvestmentAsset> assets,
  ) {
    return assets
        .where((asset) => asset.acceptsNewEntries)
        .map((asset) => InvestmentBatchEntry(asset: asset))
        .toList();
  }

  static bool acceptsIncome(InvestmentAsset asset) => asset.hasIncome;

  static bool canSave(List<InvestmentBatchEntry> entries) =>
      entries.isNotEmpty && entries.every((entry) => entry.isComplete);

  static List<InvestmentEntry> buildEntries(
    List<InvestmentBatchEntry> batch, {
    required DateTime recordedAt,
  }) {
    if (!canSave(batch)) {
      throw ArgumentError(
        'Every batch entry needs the current value before saving.',
      );
    }

    return batch.map((entry) {
      return InvestmentEntry.create(
        assetId: entry.asset.id,
        value: entry.value!,
        added: entry.added ?? 0,
        removed: entry.removed ?? 0,
        income: entry.acceptsIncome ? (entry.income ?? 0) : 0,
        recordedAt: recordedAt,
      );
    }).toList();
  }
}
