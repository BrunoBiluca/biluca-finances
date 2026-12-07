import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/services/investments_repo.dart';

class FakeInvestmentsRepo implements InvestmentsRepo {
  final List<InvestmentCategory> categories = [];
  final List<InvestmentAsset> assets = [];
  final List<InvestmentEntry> entries = [];

  bool failOnWrite = false;

  void seed({
    List<InvestmentCategory>? categories,
    List<InvestmentAsset>? assets,
    List<InvestmentEntry>? entries,
  }) {
    if (categories != null) this.categories.addAll(categories);
    if (assets != null) this.assets.addAll(assets);
    if (entries != null) this.entries.addAll(entries);
  }

  void _ensureWritable() {
    if (failOnWrite) throw StateError('write failed');
  }

  @override
  Future<List<InvestmentCategory>> getCategories() async =>
      List.unmodifiable(categories);

  @override
  Future<InvestmentCategory> saveCategory(String name) async {
    _ensureWritable();
    final normalized = name.trim();
    final existing = categories.where((c) => c.name == normalized);
    if (existing.isNotEmpty) return existing.first;

    final category = InvestmentCategory.create(normalized);
    categories.add(category);
    return category;
  }

  @override
  Future<List<InvestmentAsset>> getAssets() async => List.unmodifiable(assets);

  @override
  Future<InvestmentAsset> addAsset(InvestmentAsset asset) async {
    _ensureWritable();
    assets.add(asset);
    return asset;
  }

  @override
  Future<void> updateAsset(InvestmentAsset asset) async {
    _ensureWritable();
    final index = assets.indexWhere((item) => item.id == asset.id);
    if (index >= 0) assets[index] = asset;
  }

  @override
  Future<List<InvestmentEntry>> getEntries() async =>
      List.unmodifiable(entries);

  @override
  Future<List<InvestmentEntry>> getEntriesByAsset(String assetId) async =>
      entries.where((entry) => entry.assetId == assetId).toList();

  @override
  Future<InvestmentEntry> addEntry(InvestmentEntry entry) async {
    _ensureWritable();
    entries.add(entry);
    return entry;
  }

  @override
  Future<void> updateEntry(InvestmentEntry entry) async {
    _ensureWritable();
    final index = entries.indexWhere((item) => item.id == entry.id);
    if (index >= 0) entries[index] = entry;
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    _ensureWritable();
    entries.removeWhere((entry) => entry.id == entryId);
  }

  @override
  Future<void> addAllEntries(List<InvestmentEntry> newEntries) async {
    _ensureWritable();
    entries.addAll(newEntries);
  }
}
