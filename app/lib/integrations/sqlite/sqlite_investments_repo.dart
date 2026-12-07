import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/services/investments_repo.dart';

class SQLiteInvestmentsRepo implements InvestmentsRepo {
  static const categoriesTable = 'investment_categories';
  static const assetsTable = 'investment_assets';
  static const entriesTable = 'investment_entries';

  final Database db;

  SQLiteInvestmentsRepo(this.db);

  @override
  Future<List<InvestmentCategory>> getCategories() async {
    final rows = await db.query(categoriesTable, orderBy: 'name');
    return rows.map(InvestmentCategory.fromMap).toList();
  }

  @override
  Future<InvestmentCategory> saveCategory(String name) async {
    final normalized = name.trim();
    final existing = await db.query(
      categoriesTable,
      where: 'name = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (existing.isNotEmpty) return InvestmentCategory.fromMap(existing.first);

    final category = InvestmentCategory.create(normalized);
    await db.insert(categoriesTable, category.toMap());
    return category;
  }

  @override
  Future<List<InvestmentAsset>> getAssets() async {
    final rows = await db.query(assetsTable, orderBy: 'name');
    return rows.map(InvestmentAsset.fromMap).toList();
  }

  @override
  Future<InvestmentAsset> addAsset(InvestmentAsset asset) async {
    await db.insert(assetsTable, asset.toMap());
    return asset;
  }

  @override
  Future<void> updateAsset(InvestmentAsset asset) async {
    await db.update(
      assetsTable,
      asset.toMap(),
      where: 'id = ?',
      whereArgs: [asset.id],
    );
  }

  @override
  Future<List<InvestmentEntry>> getEntries() async {
    final rows = await db.query(entriesTable, orderBy: 'recorded_at');
    return rows.map(InvestmentEntry.fromMap).toList();
  }

  @override
  Future<List<InvestmentEntry>> getEntriesByAsset(String assetId) async {
    final rows = await db.query(
      entriesTable,
      where: 'asset_id = ?',
      whereArgs: [assetId],
      orderBy: 'recorded_at',
    );
    return rows.map(InvestmentEntry.fromMap).toList();
  }

  @override
  Future<InvestmentEntry> addEntry(InvestmentEntry entry) async {
    await db.insert(entriesTable, entry.toMap());
    return entry;
  }

  @override
  Future<void> updateEntry(InvestmentEntry entry) async {
    await db.update(
      entriesTable,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    await db.delete(
      entriesTable,
      where: 'id = ?',
      whereArgs: [entryId],
    );
  }

  @override
  Future<void> addAllEntries(List<InvestmentEntry> entries) async {
    if (entries.isEmpty) return;

    await db.transaction((txn) async {
      for (final entry in entries) {
        await txn.insert(entriesTable, entry.toMap());
      }
    });
  }
}
