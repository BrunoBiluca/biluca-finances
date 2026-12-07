import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_batch_entry.dart';
import 'package:biluca_financas/core/investments/services/investment_batch_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  InvestmentAsset assetOf(
    String id, {
    bool isActive = true,
    bool hasIncome = false,
  }) =>
      InvestmentAsset(
        id: id,
        name: 'Ativo $id',
        categoryId: 'category',
        maturity: null,
        isActive: isActive,
        hasIncome: hasIncome,
        createdAt: DateTime(2025, 1, 1),
      );

  test('initial entries list only active assets', () {
    final entries = InvestmentBatchRules.initialEntries([
      assetOf('active'),
      assetOf('discontinued', isActive: false),
    ]);

    expect(entries.map((entry) => entry.asset.id), ['active']);
    expect(entries.single.value, isNull);
  });

  test('cannot save while any current value is missing', () {
    final entries = InvestmentBatchRules.initialEntries([
      assetOf('a'),
      assetOf('b'),
    ]);

    final partiallyFilled = [
      entries.first.copyWith(value: 100),
      entries.last,
    ];

    expect(InvestmentBatchRules.canSave(entries), isFalse);
    expect(InvestmentBatchRules.canSave(partiallyFilled), isFalse);
  });

  test('can save once every current value is filled', () {
    final entries = InvestmentBatchRules.initialEntries([
      assetOf('a'),
      assetOf('b'),
    ]);

    final filled = entries.map((entry) => entry.copyWith(value: 100)).toList();

    expect(InvestmentBatchRules.canSave(filled), isTrue);
  });

  test('does not allow an empty batch', () {
    expect(InvestmentBatchRules.canSave(const []), isFalse);
  });

  test('only assets with income accept an income value', () {
    final withIncome = assetOf('a', hasIncome: true);
    final withoutIncome = assetOf('b');

    expect(InvestmentBatchRules.acceptsIncome(withIncome), isTrue);
    expect(InvestmentBatchRules.acceptsIncome(withoutIncome), isFalse);

    final entries = InvestmentBatchRules.buildEntries(
      [
        InvestmentBatchEntry(asset: withIncome, value: 100, income: 7),
        InvestmentBatchEntry(asset: withoutIncome, value: 200, income: 9),
      ],
      recordedAt: DateTime(2026, 5, 1),
    );

    expect(entries.first.income, 7);
    expect(entries.last.income, 0);
  });

  test('builds entries with the batch values and date', () {
    final entries = InvestmentBatchRules.buildEntries(
      [
        InvestmentBatchEntry(
          asset: assetOf('a', hasIncome: true),
          value: 1000,
          added: 100,
          removed: 20,
          income: 15,
        ),
      ],
      recordedAt: DateTime(2026, 5, 31),
    );

    final entry = entries.single;
    expect(entry.assetId, 'a');
    expect(entry.value, 1000);
    expect(entry.added, 100);
    expect(entry.removed, 20);
    expect(entry.income, 15);
    expect(entry.recordedAt, DateTime(2026, 5, 31));
  });

  test('refuses to build entries from an incomplete batch', () {
    expect(
      () => InvestmentBatchRules.buildEntries(
        [
          InvestmentBatchEntry(asset: assetOf('a')),
        ],
        recordedAt: DateTime(2026, 5, 31),
      ),
      throwsArgumentError,
    );
  });
}
