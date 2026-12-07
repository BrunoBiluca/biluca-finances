import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InvestmentCategory', () {
    test('round-trips through a database map', () {
      final category = InvestmentCategory.create('  Renda Fixa  ');

      final restored = InvestmentCategory.fromMap(category.toMap());

      expect(category.name, 'Renda Fixa');
      expect(restored, category);
    });
  });

  group('InvestmentAsset', () {
    test('round-trips through a database map', () {
      final asset = InvestmentAsset.create(
        name: ' LCA Agrolend ',
        categoryId: 'fixed-income',
        maturity: DateTime(2029, 5, 15),
        hasIncome: true,
      );

      final restored = InvestmentAsset.fromMap(asset.toMap());

      expect(restored.name, 'LCA Agrolend');
      expect(restored.categoryId, 'fixed-income');
      expect(restored.maturity, DateTime(2029, 5, 15));
      expect(restored.isActive, isTrue);
      expect(restored.hasIncome, isTrue);
    });

    test('accepts assets without maturity', () {
      final asset = InvestmentAsset.create(
        name: 'Fundo',
        categoryId: 'funds',
        createdAt: DateTime(2026, 1, 1),
      );

      final restored = InvestmentAsset.fromMap(asset.toMap());

      expect(restored.maturity, isNull);
    });

    test('discontinued assets do not accept new entries', () {
      final asset = InvestmentAsset.create(
        name: 'Fundo encerrado',
        categoryId: 'funds',
        isActive: false,
      );

      expect(asset.isDiscontinued, isTrue);
      expect(asset.acceptsNewEntries, isFalse);
    });
  });

  group('InvestmentEntry', () {
    test('considers value minus added plus removed', () {
      final entry = InvestmentEntry.create(
        assetId: 'asset',
        value: 1200,
        added: 300,
        removed: 100,
        recordedAt: DateTime(2026, 1, 10),
      );

      expect(entry.consideredValue, 1000);
    });

    test('round-trips through a database map', () {
      final entry = InvestmentEntry.create(
        assetId: 'asset',
        value: 500,
        added: 50,
        removed: 10,
        income: 5,
        recordedAt: DateTime(2026, 1, 10),
      );

      final restored = InvestmentEntry.fromMap(entry.toMap());

      expect(restored.assetId, 'asset');
      expect(restored.value, 500);
      expect(restored.added, 50);
      expect(restored.removed, 10);
      expect(restored.income, 5);
      expect(restored.recordedAt, DateTime(2026, 1, 10));
    });
  });
}
