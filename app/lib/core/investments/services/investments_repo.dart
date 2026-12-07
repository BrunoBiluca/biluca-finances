import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';

abstract class InvestmentsRepo {
  Future<List<InvestmentCategory>> getCategories();

  /// Returns the category with [name], registering it when it does not exist.
  Future<InvestmentCategory> saveCategory(String name);

  Future<List<InvestmentAsset>> getAssets();
  Future<InvestmentAsset> addAsset(InvestmentAsset asset);
  Future<void> updateAsset(InvestmentAsset asset);

  Future<List<InvestmentEntry>> getEntries();
  Future<List<InvestmentEntry>> getEntriesByAsset(String assetId);
  Future<InvestmentEntry> addEntry(InvestmentEntry entry);
  Future<void> updateEntry(InvestmentEntry entry);
  Future<void> deleteEntry(String entryId);

  /// Saves every entry in a single transaction.
  Future<void> addAllEntries(List<InvestmentEntry> entries);
}
