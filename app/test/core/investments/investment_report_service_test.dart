import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/services/investment_report_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = InvestmentReportService();
  final now = DateTime(2026, 9, 20);

  final category = const InvestmentCategory(id: 'cat-rf', name: 'Renda Fixa');
  final otherCategory = const InvestmentCategory(id: 'cat-fii', name: 'FII');

  InvestmentAsset assetOf(String id, {String categoryId = 'cat-rf'}) =>
      InvestmentAsset(
        id: id,
        name: 'Ativo $id',
        categoryId: categoryId,
        maturity: null,
        isActive: true,
        hasIncome: true,
        createdAt: DateTime(2025, 1, 1),
      );

  InvestmentEntry entryOf(
    String assetId,
    DateTime date, {
    double value = 1000,
    double added = 0,
    double removed = 0,
    double income = 0,
  }) =>
      InvestmentEntry(
        id: '$assetId-${date.toIso8601String()}-$value',
        assetId: assetId,
        value: value,
        added: added,
        removed: removed,
        income: income,
        recordedAt: date,
      );

  group('months in a period', () {
    test('last 12 months ends at the current month', () {
      final months = service.monthsFor(
        const InvestmentPeriod.last12Months(),
        now: now,
        entries: const [],
      );

      expect(months, hasLength(12));
      expect(months.first, DateTime(2025, 10));
      expect(months.last, DateTime(2026, 9));
    });

    test('last 12 months starts at the first month with an entry in range', () {
      final months = service.monthsFor(
        const InvestmentPeriod.last12Months(),
        now: now,
        entries: [
          entryOf('a', DateTime(2025, 9, 10)),
          entryOf('a', DateTime(2026, 4, 10)),
        ],
      );

      expect(months, hasLength(6));
      expect(months.first, DateTime(2026, 4));
      expect(months.last, DateTime(2026, 9));
    });

    test('last 12 months keeps the full window when entries are only older',
        () {
      final months = service.monthsFor(
        const InvestmentPeriod.last12Months(),
        now: now,
        entries: [entryOf('a', DateTime(2025, 9, 10))],
      );

      expect(months, hasLength(12));
      expect(months.first, DateTime(2025, 10));
      expect(months.last, DateTime(2026, 9));
    });

    test('a year covers every month of that year', () {
      final months = service.monthsFor(
        const InvestmentPeriod.forYear(2025),
        now: now,
        entries: const [],
      );

      expect(months, hasLength(12));
      expect(months.first, DateTime(2025, 1));
      expect(months.last, DateTime(2025, 12));
    });

    test('all time starts at the earliest entry month', () {
      final months = service.monthsFor(
        const InvestmentPeriod.allTime(),
        now: now,
        entries: [
          entryOf('a', DateTime(2025, 3, 10)),
          entryOf('a', DateTime(2025, 1, 10)),
        ],
      );

      expect(months.first, DateTime(2025, 1));
      expect(months.last, DateTime(2026, 9));
    });
  });

  group('monthly patrimony', () {
    test('uses the latest entry of the month as value minus added plus removed',
        () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), value: 1000, added: 100),
          entryOf('a', DateTime(2026, 1, 20), value: 1200, removed: 50),
        ],
      );

      expect(snapshots.single.totalConsidered, 1250);
      expect(snapshots.single.totalGross, 1200);
      expect(snapshots.single.added, 100);
      expect(snapshots.single.removed, 50);
    });

    test('ignores assets without an entry in the month', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 2)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), value: 1000),
          entryOf('b', DateTime(2026, 2, 10), value: 400),
        ],
      );

      expect(snapshots.single.totalConsidered, 400);
    });

    test('sums the income of every entry in the month', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), income: 12),
          entryOf('a', DateTime(2026, 1, 20), income: 8),
        ],
      );

      expect(snapshots.single.income, 20);
    });
  });

  group('relation and earnings against the previous month', () {
    test('computes relation and earnings from the previous month total', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1), DateTime(2026, 2)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), value: 1000),
          entryOf('a', DateTime(2026, 2, 10), value: 1100, income: 20),
        ],
      );

      expect(snapshots.first.previousRelation, isNull);
      expect(snapshots.first.earnings, isNull);
      expect(snapshots.last.previousRelation, closeTo(0.1, 0.0001));
      expect(snapshots.last.earnings, 120);
    });

    test('uses current considered and previous gross totals for relation', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1), DateTime(2026, 2)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), value: 800, added: 100),
          entryOf(
            'a',
            DateTime(2026, 1, 20),
            value: 1000,
            added: 200,
            removed: 50,
          ),
          entryOf('b', DateTime(2026, 1, 15), value: 500),
          entryOf(
            'a',
            DateTime(2026, 2, 10),
            value: 1200,
            added: 100,
            removed: 20,
            income: 10,
          ),
          entryOf(
            'b',
            DateTime(2026, 2, 10),
            value: 550,
            removed: 30,
            income: 5,
          ),
        ],
      );

      expect(snapshots.last.totalConsidered, 1700);
      expect(snapshots.last.totalGross, 1750);
      expect(snapshots.last.previousRelation, closeTo(200 / 1500, 0.0001));
      expect(snapshots.last.earnings, 215);
    });

    test('has no relation when the previous month has no entries', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1), DateTime(2026, 2)],
        entries: [
          entryOf('a', DateTime(2026, 2, 10), value: 500),
        ],
      );

      expect(snapshots.last.previousRelation, isNull);
      expect(snapshots.last.earnings, 500);
    });

    test('has no relation when the previous gross total is zero', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1), DateTime(2026, 2)],
        entries: [
          entryOf('a', DateTime(2026, 1, 10), value: 0),
          entryOf('a', DateTime(2026, 2, 10), value: 500),
        ],
      );

      expect(snapshots.last.previousRelation, isNull);
    });
  });

  group('period summary', () {
    test('consolidates patrimony, earnings, invested, withdrawn and income',
        () {
      final entries = [
        entryOf('a', DateTime(2026, 1, 10), value: 1000),
        entryOf('a', DateTime(2026, 2, 10), value: 1100, added: 50, income: 10),
        entryOf('a', DateTime(2026, 3, 10),
            value: 1250, removed: 30, income: 15),
      ];
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1), DateTime(2026, 2), DateTime(2026, 3)],
        entries: entries,
      );

      final summary = service.summarize(snapshots, entries: entries);

      expect(summary.totalPatrimony, 1250);
      expect(summary.invested, 50);
      expect(summary.withdrawn, 30);
      expect(summary.contribution, 20);
      expect(summary.income, 25);
      expect(summary.growthRelation, closeTo(0.28, 0.0001));
      expect(summary.totalEarnings, closeTo(60 + 195, 0.0001));
    });

    test('averages available monthly relations and ignores empty months', () {
      final entries = [
        entryOf('a', DateTime(2025, 1, 10)),
        entryOf('a', DateTime(2025, 12, 10)),
      ];
      final snapshots = [
        for (var month = 1; month <= 12; month++)
          InvestmentMonthSnapshot(
            month: DateTime(2025, month),
            totalConsidered: 1000,
            totalGross: 1000,
            income: 0,
            added: 0,
            removed: 0,
            previousRelation: month == 1
                ? 0.02
                : month == 12
                    ? 0.01
                    : -1,
            earnings: 0,
          ),
      ];

      final summary = service.summarize(snapshots, entries: entries);

      expect(summary.averageMonthlyRelation, closeTo(0.015, 0.0001));
    });

    test('has no average when no monthly relation is available', () {
      final entries = [entryOf('a', DateTime(2026, 1, 10))];
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1)],
        entries: entries,
      );

      final summary = service.summarize(snapshots, entries: entries);

      expect(summary.averageMonthlyRelation, isNull);
    });

    test('uses gross patrimony from the final month of the selected period',
        () {
      final report = service.buildReport(
        assets: [assetOf('a'), assetOf('b')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2024, 12, 10), value: 800),
          entryOf('a', DateTime(2025, 2, 10), value: 1000, added: 200),
          entryOf('b', DateTime(2024, 10, 10), value: 500, added: 100),
          entryOf('b', DateTime(2025, 11, 10), value: 700),
          entryOf('a', DateTime(2025, 12, 10), value: 1200),
          entryOf('b', DateTime(2026, 1, 1), value: 900),
        ],
        period: const InvestmentPeriod.forYear(2025),
        now: now,
      );

      expect(report.months.last.totalGross, 1200);
      expect(report.summary.totalPatrimony, 1200);
    });

    test('does not present growth for a single month period', () {
      final snapshots = service.buildSnapshots(
        months: [DateTime(2026, 1)],
        entries: [entryOf('a', DateTime(2026, 1, 10), value: 1000)],
      );

      final summary = service.summarize(
        snapshots,
        entries: [entryOf('a', DateTime(2026, 1, 10), value: 1000)],
      );

      expect(summary.growthRelation, isNull);
      expect(summary.totalEarnings, 0);
    });
  });

  group('category report', () {
    test('lists only categories with investments in the period', () {
      final report = service.buildReport(
        assets: [assetOf('a'), assetOf('b', categoryId: 'cat-fii')],
        categories: [category, otherCategory],
        entries: [entryOf('a', DateTime(2026, 8, 10), value: 1000)],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      expect(report.categories, hasLength(1));
      expect(report.categories.single.category.id, 'cat-rf');
    });

    test('computes proportions inside the category', () {
      final report = service.buildReport(
        assets: [assetOf('a'), assetOf('b')],
        categories: [category, otherCategory],
        entries: [
          entryOf('a', DateTime(2026, 8, 10), value: 750),
          entryOf('b', DateTime(2026, 8, 10), value: 250),
        ],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      final assets = report.categories.single.assets;
      expect(assets.first.proportion, closeTo(0.75, 0.0001));
      expect(assets.last.proportion, closeTo(0.25, 0.0001));
    });

    test('sums the monthly earnings into the period earnings', () {
      final report = service.buildReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 7, 10), value: 1000),
          entryOf('a', DateTime(2026, 8, 10), value: 1200),
        ],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      final metrics = report.categories.single.assets.single;
      final monthlySum = metrics.monthlyEarnings
          .fold<double>(0, (sum, value) => sum + (value ?? 0));

      expect(metrics.periodEarnings, closeTo(monthlySum, 0.0001));
      expect(metrics.periodEarnings, closeTo(200, 0.0001));
      expect(metrics.monthlyEarnings, hasLength(3));
    });

    test('calculates monthly return rates including monthly income', () {
      final report = service.buildReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 7, 10), value: 1000),
          entryOf('a', DateTime(2026, 8, 10), value: 1200, income: 20),
        ],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      final metrics = report.categories.single.assets.single;

      expect(metrics.monthlyReturnRates, hasLength(3));
      expect(metrics.monthlyReturnRates[0], isNull);
      expect(metrics.monthlyReturnRates[1], closeTo(0.22, 0.0001));
      expect(metrics.monthlyReturnRates[2], isNull);
    });

    test('has no monthly return rate when the reference value is zero', () {
      final report = service.buildReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 7, 10), value: 0),
          entryOf('a', DateTime(2026, 8, 10), value: 100),
        ],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      final metrics = report.categories.single.assets.single;

      expect(metrics.monthlyReturnRates, everyElement(isNull));
    });

    test('computes growth and income ratio per investment', () {
      final report = service.buildReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 7, 10), value: 1000),
          entryOf('a', DateTime(2026, 8, 10), value: 1500, income: 150),
        ],
        period: const InvestmentPeriod.last12Months(),
        now: now,
      );

      final metrics = report.categories.single.assets.single;

      expect(metrics.currentValue, 1500);
      expect(metrics.growthRelation, closeTo(0.5, 0.0001));
      expect(metrics.totalIncome, 150);
      expect(metrics.incomeToValueRatio, closeTo(0.1, 0.0001));
    });

    test('aggregates period movements and uses the latest value by period end',
        () {
      final report = service.buildReport(
        assets: [assetOf('a'), assetOf('b')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2024, 12, 10), value: 800),
          entryOf(
            'a',
            DateTime(2025, 1, 15),
            value: 900,
            added: 100,
            removed: 10,
          ),
          entryOf(
            'a',
            DateTime(2025, 3, 10),
            value: 1100,
            added: 50,
            removed: 20,
          ),
          entryOf(
            'a',
            DateTime(2025, 3, 20),
            value: 1200,
            added: 25,
            removed: 5,
          ),
          entryOf('a', DateTime(2026, 1, 1), value: 5000),
          entryOf('b', DateTime(2024, 11, 10), value: 500),
        ],
        period: const InvestmentPeriod.forYear(2025),
        now: now,
      );

      final assets = report.categories.single.assets;
      final firstAsset =
          assets.singleWhere((metrics) => metrics.asset.id == 'a');
      final olderAsset =
          assets.singleWhere((metrics) => metrics.asset.id == 'b');

      expect(firstAsset.added, 175);
      expect(firstAsset.removed, 35);
      expect(firstAsset.updatedAt, DateTime(2025, 3, 20));
      expect(firstAsset.currentValue, 1180);
      expect(olderAsset.added, 0);
      expect(olderAsset.removed, 0);
      expect(olderAsset.updatedAt, DateTime(2024, 11, 10));
      expect(olderAsset.currentValue, 500);
    });
  });

  group('month report', () {
    test('consolidates the selected month and its categories', () {
      final report = service.buildMonthReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 7, 10), value: 1000),
          entryOf('a', DateTime(2026, 8, 10), value: 1100, income: 25),
        ],
        month: DateTime(2026, 8),
      );

      expect(report.summary.totalPatrimony, 1100);
      expect(report.summary.totalEarnings, 125);
      expect(report.summary.growthRelation, closeTo(0.1, 0.0001));
      expect(report.categories.single.assets.single.income, 25);
      expect(
        report.categories.single.assets.single.earnings,
        closeTo(125, 0.0001),
      );
      expect(
        report.categories.single.assets.single.monthlyReturnRate,
        closeTo(0.125, 0.0001),
      );
    });

    test('has no monthly return rate without a non-zero baseline', () {
      final report = service.buildMonthReport(
        assets: [assetOf('no-baseline'), assetOf('zero-baseline')],
        categories: [category],
        entries: [
          entryOf('no-baseline', DateTime(2026, 8, 10), value: 500),
          entryOf('zero-baseline', DateTime(2026, 7, 10), value: 0),
          entryOf('zero-baseline', DateTime(2026, 8, 10), value: 100),
        ],
        month: DateTime(2026, 8),
      );
      final noBaseline = report.categories.single.assets
          .singleWhere((metrics) => metrics.asset.id == 'no-baseline');
      final zeroBaseline = report.categories.single.assets
          .singleWhere((metrics) => metrics.asset.id == 'zero-baseline');

      expect(noBaseline.monthlyReturnRate, isNull);
      expect(zeroBaseline.monthlyReturnRate, isNull);
    });

    test('includes previous-month rates for selected and previous-only assets',
        () {
      final selectedAsset = assetOf('selected');
      final previousOnlyAsset = assetOf('previous-only');
      final report = service.buildMonthReport(
        assets: [selectedAsset, previousOnlyAsset],
        categories: [category],
        entries: [
          entryOf('selected', DateTime(2026, 6, 10), value: 1000),
          entryOf('selected', DateTime(2026, 7, 10), value: 1100),
          entryOf('selected', DateTime(2026, 8, 10), value: 1210),
          entryOf('previous-only', DateTime(2026, 6, 10), value: 500),
          entryOf('previous-only', DateTime(2026, 7, 10), value: 600),
        ],
        month: DateTime(2026, 8),
      );
      final categoryReport = report.categories.single;

      expect(
        categoryReport.assets.map((metrics) => metrics.asset.id),
        ['selected'],
      );
      expect(
        categoryReport.previousMonthAssets.map((metrics) => metrics.asset.id),
        ['selected', 'previous-only'],
      );
      expect(
        categoryReport.previousMonthAssets.first.monthlyReturnRate,
        closeTo(0.1, 0.0001),
      );
      expect(
        categoryReport.assets.single.monthlyReturnRate,
        closeTo(0.1, 0.0001),
      );
      expect(
        categoryReport.previousMonthAssets.last.monthlyReturnRate,
        closeTo(0.2, 0.0001),
      );
    });

    test('uses gross values for the selected month patrimony', () {
      final report = service.buildMonthReport(
        assets: [assetOf('a'), assetOf('b')],
        categories: [category],
        entries: [
          entryOf('a', DateTime(2026, 8, 10), value: 1000, added: 100),
          entryOf(
            'a',
            DateTime(2026, 8, 20),
            value: 1100,
            added: 200,
            removed: 50,
          ),
          entryOf('b', DateTime(2026, 8, 15), value: 500),
        ],
        month: DateTime(2026, 8),
      );

      expect(report.snapshot.totalConsidered, 1450);
      expect(report.snapshot.totalGross, 1600);
      expect(report.summary.totalPatrimony, 1600);
    });

    test('has no categories when no investment has an entry in the month', () {
      final report = service.buildMonthReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [entryOf('a', DateTime(2026, 7, 10), value: 1000)],
        month: DateTime(2026, 8),
      );

      expect(report.categories, isEmpty);
      expect(report.summary.totalPatrimony, 0);
    });

    test('aggregates movements and update date within the selected month', () {
      final report = service.buildMonthReport(
        assets: [assetOf('a')],
        categories: [category],
        entries: [
          entryOf(
            'a',
            DateTime(2026, 8, 10),
            value: 1000,
            added: 100,
            removed: 10,
          ),
          entryOf(
            'a',
            DateTime(2026, 8, 20),
            value: 1100,
            added: 50,
            removed: 25,
          ),
        ],
        month: DateTime(2026, 8),
      );
      final metrics = report.categories.single.assets.single;

      expect(metrics.added, 150);
      expect(metrics.removed, 35);
      expect(metrics.updatedAt, DateTime(2026, 8, 20));
    });
  });

  group('asset summary', () {
    test('compares dated values and adds income for each recent period', () {
      final summary = service.summarizeAsset(
        asset: assetOf('a'),
        category: category,
        entries: [
          entryOf('a', DateTime(2025, 9, 15), value: 600),
          entryOf('a', DateTime(2026, 6, 30), value: 800),
          entryOf(
            'a',
            DateTime(2026, 8, 20),
            value: 1110,
            added: 100,
            removed: 10,
            income: 5,
          ),
          entryOf(
            'a',
            DateTime(2026, 9, 30),
            value: 1300,
            added: 200,
            income: 20,
          ),
        ],
      );

      expect(summary.currentValue, 1300);
      expect(summary.last1MonthEarnings, closeTo(100, 0.0001));
      expect(summary.last3MonthsEarnings, closeTo(325, 0.0001));
      expect(summary.last12MonthsEarnings, closeTo(525, 0.0001));
    });

    test('clamps the reference date to the last day of shorter months', () {
      final summary = service.summarizeAsset(
        asset: assetOf('a'),
        category: category,
        entries: [
          entryOf('a', DateTime(2026, 2, 28), value: 900),
          entryOf('a', DateTime(2026, 3, 1), value: 950),
          entryOf('a', DateTime(2026, 3, 31), value: 1000),
        ],
      );

      expect(summary.last1MonthEarnings, 100);
    });

    test('marks a period unavailable without a reference entry', () {
      final summary = service.summarizeAsset(
        asset: assetOf('a'),
        category: category,
        entries: [
          entryOf('a', DateTime(2026, 9, 10), value: 1200, income: 50),
        ],
      );

      expect(summary.currentValue, 1200);
      expect(summary.last1MonthEarnings, isNull);
      expect(summary.last3MonthsEarnings, isNull);
      expect(summary.last12MonthsEarnings, isNull);
    });

    test('does not use an older month as the previous-month reference', () {
      final summary = service.summarizeAsset(
        asset: assetOf('a'),
        category: category,
        entries: [
          entryOf('a', DateTime(2026, 9, 10), value: 900),
          entryOf('a', DateTime(2026, 12, 10), value: 1200),
        ],
      );

      expect(summary.last1MonthEarnings, isNull);
      expect(summary.last3MonthsEarnings, 300);
      expect(summary.last12MonthsEarnings, isNull);
    });

    test('marks an asset without entries', () {
      final summary = service.summarizeAsset(
        asset: assetOf('a'),
        category: category,
        entries: const [],
      );

      expect(summary.hasEntries, isFalse);
      expect(summary.currentValue, isNull);
      expect(summary.last1MonthEarnings, isNull);
      expect(summary.last3MonthsEarnings, isNull);
      expect(summary.last12MonthsEarnings, isNull);
    });
  });

  group('asset contribution', () {
    test('is the total added minus the total removed', () {
      final contribution = service.assetContribution([
        entryOf('a', DateTime(2026, 1, 10), added: 100),
        entryOf('a', DateTime(2026, 2, 10), added: 50, removed: 30),
        entryOf('a', DateTime(2026, 3, 10), removed: 40),
      ]);

      expect(contribution, 80);
    });

    test('is negative when withdrawals exceed contributions', () {
      final contribution = service.assetContribution([
        entryOf('a', DateTime(2026, 1, 10), added: 10, removed: 100),
      ]);

      expect(contribution, -90);
    });
  });
}
