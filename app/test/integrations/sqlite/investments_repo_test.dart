import 'package:biluca_financas/common/logging/logger_manager.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/integrations/sqlite/sqlite_investments_repo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'helpers/memory_db_provider.dart';

void main() {
  setUpAll(() {
    GetIt.I.registerSingleton<LoggerManager>(LoggerManager());
    MemoryDBProvider.i.init();
  });

  tearDown(() async {
    final db = await MemoryDBProvider.i.database;
    await db.close();
    await MemoryDBProvider.i.clear(db);
  });

  Future<SQLiteInvestmentsRepo> buildRepo() async =>
      SQLiteInvestmentsRepo(await MemoryDBProvider.i.database);

  test('starts with no categories, assets or entries', () async {
    final repo = await buildRepo();

    expect(await repo.getCategories(), isEmpty);
    expect(await repo.getAssets(), isEmpty);
    expect(await repo.getEntries(), isEmpty);
  });

  test('registers a category once and reuses it by name', () async {
    final repo = await buildRepo();

    final first = await repo.saveCategory('Renda Fixa');
    final second = await repo.saveCategory('Renda Fixa');

    expect(second.id, first.id);
    expect(await repo.getCategories(), hasLength(1));
  });

  test('stores and updates an asset', () async {
    final repo = await buildRepo();
    final category = await repo.saveCategory('FII');
    final asset = InvestmentAsset.create(
      name: 'HGLG11',
      categoryId: category.id,
    );

    await repo.addAsset(asset);
    await repo.updateAsset(asset.copyWith(name: 'CSHG Logística'));

    final stored = (await repo.getAssets()).single;
    expect(stored.name, 'CSHG Logística');
    expect(stored.categoryId, category.id);
  });

  test('stores entries by asset ordered by date', () async {
    final repo = await buildRepo();
    final category = await repo.saveCategory('Ações');
    final asset =
        InvestmentAsset.create(name: 'BBAS3', categoryId: category.id);
    await repo.addAsset(asset);
    final other =
        InvestmentAsset.create(name: 'AAPL34', categoryId: category.id);
    await repo.addAsset(other);

    await repo.addAllEntries([
      InvestmentEntry.create(
        assetId: asset.id,
        value: 200,
        recordedAt: DateTime(2026, 2, 1),
      ),
      InvestmentEntry.create(
        assetId: asset.id,
        value: 100,
        recordedAt: DateTime(2026, 1, 1),
      ),
      InvestmentEntry.create(
        assetId: other.id,
        value: 50,
        recordedAt: DateTime(2026, 1, 15),
      ),
    ]);

    final assetEntries = await repo.getEntriesByAsset(asset.id);
    expect(assetEntries.map((entry) => entry.value), [100, 200]);
    expect(await repo.getEntries(), hasLength(3));
  });

  test('updates an entry while preserving its identity', () async {
    final repo = await buildRepo();
    final category = await repo.saveCategory('Renda Fixa');
    final asset = InvestmentAsset.create(name: 'CDB', categoryId: category.id);
    await repo.addAsset(asset);
    final entry = InvestmentEntry.create(
      assetId: asset.id,
      value: 100,
      recordedAt: DateTime(2026, 1, 1),
    );
    await repo.addEntry(entry);

    await repo.updateEntry(
      InvestmentEntry(
        id: entry.id,
        assetId: entry.assetId,
        value: 150,
        added: 25,
        removed: 5,
        income: 10,
        recordedAt: DateTime(2026, 2, 1),
      ),
    );

    final updated = (await repo.getEntries()).single;
    expect(updated.id, entry.id);
    expect(updated.assetId, asset.id);
    expect(updated.value, 150);
    expect(updated.added, 25);
    expect(updated.removed, 5);
    expect(updated.income, 10);
    expect(updated.recordedAt, DateTime(2026, 2, 1));
  });

  test('deletes only the requested entry', () async {
    final repo = await buildRepo();
    final category = await repo.saveCategory('Renda Fixa');
    final asset = InvestmentAsset.create(name: 'CDB', categoryId: category.id);
    await repo.addAsset(asset);
    final first = InvestmentEntry.create(
      assetId: asset.id,
      value: 100,
      recordedAt: DateTime(2026, 1, 1),
    );
    final second = InvestmentEntry.create(
      assetId: asset.id,
      value: 200,
      recordedAt: DateTime(2026, 2, 1),
    );
    await repo.addAllEntries([first, second]);

    await repo.deleteEntry(first.id);

    expect(
      (await repo.getEntries()).map((entry) => entry.id),
      [second.id],
    );
  });

  test('addAllEntries rolls back the whole batch on failure', () async {
    final repo = await buildRepo();
    final category = await repo.saveCategory('Tesouro');
    final asset =
        InvestmentAsset.create(name: 'IPCA+', categoryId: category.id);
    await repo.addAsset(asset);

    await expectLater(
      repo.addAllEntries([
        InvestmentEntry(
          id: 'duplicated',
          assetId: asset.id,
          value: 100,
          recordedAt: DateTime(2026, 1, 1),
        ),
        InvestmentEntry(
          id: 'duplicated',
          assetId: asset.id,
          value: 200,
          recordedAt: DateTime(2026, 2, 1),
        ),
      ]),
      throwsA(anything),
    );

    expect(await repo.getEntries(), isEmpty);
  });
}
