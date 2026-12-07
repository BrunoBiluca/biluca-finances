import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_metrics.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_category_report.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/models/investment_period_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_report.dart';

class InvestmentReportService {
  const InvestmentReportService();

  List<DateTime> monthsFor(
    InvestmentPeriod period, {
    required DateTime now,
    required List<InvestmentEntry> entries,
  }) {
    final currentMonth = DateTime(now.year, now.month);
    switch (period.kind) {
      case InvestmentPeriodKind.last12Months:
        final windowStart =
            DateTime(currentMonth.year, currentMonth.month - 11);
        DateTime? firstMonthWithEntry;
        for (final entry in entries) {
          final entryMonth =
              DateTime(entry.recordedAt.year, entry.recordedAt.month);
          if (entryMonth.isBefore(windowStart) ||
              entryMonth.isAfter(currentMonth)) {
            continue;
          }
          final first = firstMonthWithEntry;
          if (first == null || entryMonth.isBefore(first)) {
            firstMonthWithEntry = entryMonth;
          }
        }
        return _monthsBetween(
          firstMonthWithEntry ?? windowStart,
          currentMonth,
        );
      case InvestmentPeriodKind.year:
        final year = period.year!;
        return _monthsBetween(DateTime(year, 1), DateTime(year, 12));
      case InvestmentPeriodKind.last5Years:
        return _monthsBetween(
          DateTime(currentMonth.year, currentMonth.month - 59),
          currentMonth,
        );
      case InvestmentPeriodKind.allTime:
        final earliest = _earliestMonth(entries) ?? currentMonth;
        return _monthsBetween(earliest, currentMonth);
    }
  }

  List<int> availableYears({
    required List<InvestmentEntry> entries,
    required DateTime now,
  }) {
    final earliest = _earliestMonth(entries) ?? DateTime(now.year, now.month);
    final years = <int>[];
    for (var year = now.year; year >= earliest.year; year--) {
      years.add(year);
    }
    return years;
  }

  List<InvestmentMonthSnapshot> buildSnapshots({
    required List<DateTime> months,
    required List<InvestmentEntry> entries,
  }) {
    final snapshots = <InvestmentMonthSnapshot>[];
    double? previousGrossTotal;

    for (final month in months) {
      final totals = _totalsForMonth(month, entries);
      final earnings = previousGrossTotal == null
          ? null
          : totals.totalConsidered + totals.income - previousGrossTotal;
      final relation = previousGrossTotal == null || previousGrossTotal == 0
          ? null
          : (totals.totalConsidered - previousGrossTotal) / previousGrossTotal;

      snapshots.add(
        InvestmentMonthSnapshot(
          month: month,
          totalConsidered: totals.totalConsidered,
          totalGross: totals.totalGross,
          income: totals.income,
          added: totals.added,
          removed: totals.removed,
          previousRelation: relation,
          earnings: earnings,
        ),
      );
      previousGrossTotal = totals.totalGross;
    }

    return snapshots;
  }

  InvestmentPeriodSummary summarize(
    List<InvestmentMonthSnapshot> months, {
    required List<InvestmentEntry> entries,
  }) {
    if (months.isEmpty) {
      return const InvestmentPeriodSummary(
        totalPatrimony: 0,
        totalEarnings: 0,
        growthRelation: null,
        averageMonthlyRelation: null,
        invested: 0,
        withdrawn: 0,
        income: 0,
      );
    }

    final first = months.first;
    final last = months.last;
    final growthRelation = months.length < 2 || first.totalConsidered == 0
        ? null
        : (last.totalConsidered - first.totalConsidered) /
            first.totalConsidered;
    final availableMonthlyRelations = months
        .where(
          (month) =>
              month.previousRelation != null &&
              _entriesInMonth(entries, month.month).isNotEmpty,
        )
        .map((month) => month.previousRelation!);
    final relations = availableMonthlyRelations.toList();
    final averageMonthlyRelation = relations.isEmpty
        ? null
        : relations.reduce((sum, relation) => sum + relation) /
            relations.length;

    return InvestmentPeriodSummary(
      totalPatrimony: last.totalGross,
      totalEarnings:
          months.fold<double>(0, (sum, month) => sum + (month.earnings ?? 0)),
      growthRelation: growthRelation,
      averageMonthlyRelation: averageMonthlyRelation,
      invested: months.fold<double>(0, (sum, month) => sum + month.added),
      withdrawn: months.fold<double>(0, (sum, month) => sum + month.removed),
      income: months.fold<double>(0, (sum, month) => sum + month.income),
    );
  }

  InvestmentReport buildReport({
    required List<InvestmentAsset> assets,
    required List<InvestmentCategory> categories,
    required List<InvestmentEntry> entries,
    required InvestmentPeriod period,
    required DateTime now,
  }) {
    final months = monthsFor(period, now: now, entries: entries);
    final snapshots = buildSnapshots(months: months, entries: entries);

    return InvestmentReport(
      period: period,
      months: snapshots,
      summary: summarize(snapshots, entries: entries),
      categories: _buildCategoryReports(
        assets: assets,
        categories: categories,
        entries: entries,
        months: months,
      ),
    );
  }

  InvestmentMonthReport buildMonthReport({
    required List<InvestmentAsset> assets,
    required List<InvestmentCategory> categories,
    required List<InvestmentEntry> entries,
    required DateTime month,
  }) {
    final monthStart = DateTime(month.year, month.month);
    final previousMonth = DateTime(month.year, month.month - 1);
    final snapshots = buildSnapshots(
      months: [previousMonth, monthStart],
      entries: entries,
    );
    final snapshot = snapshots.last;

    return InvestmentMonthReport(
      snapshot: snapshot,
      summary: InvestmentPeriodSummary(
        totalPatrimony: snapshot.totalGross,
        totalEarnings: snapshot.earnings ?? 0,
        growthRelation: snapshot.previousRelation,
        averageMonthlyRelation: null,
        invested: snapshot.added,
        withdrawn: snapshot.removed,
        income: snapshot.income,
      ),
      categories: _buildMonthCategoryReports(
        assets: assets,
        categories: categories,
        entries: entries,
        month: monthStart,
      ),
    );
  }

  InvestmentAssetSummary summarizeAsset({
    required InvestmentAsset asset,
    required InvestmentCategory? category,
    required List<InvestmentEntry> entries,
  }) {
    final assetEntries = _sortedEntries(entries);
    final lastEntry = assetEntries.isEmpty ? null : assetEntries.last;

    return InvestmentAssetSummary(
      asset: asset,
      category: category,
      lastEntry: lastEntry,
      last1MonthEarnings: _assetEarningsOverMonths(assetEntries, months: 1),
      last3MonthsEarnings: _assetEarningsOverMonths(assetEntries, months: 3),
      last12MonthsEarnings: _assetEarningsOverMonths(assetEntries, months: 12),
    );
  }

  double assetContribution(Iterable<InvestmentEntry> entries) => entries.fold(
        0,
        (total, entry) => total + entry.added - entry.removed,
      );

  double? _assetEarningsOverMonths(
    List<InvestmentEntry> entries, {
    required int months,
  }) {
    if (entries.length < 2) return null;

    final finalIndex = entries.length - 1;
    final finalEntry = entries[finalIndex];
    var referenceIndex = -1;

    if (months == 1) {
      final previousMonth = DateTime(
        finalEntry.recordedAt.year,
        finalEntry.recordedAt.month - 1,
      );
      for (var index = 0; index < finalIndex; index++) {
        final recordedAt = entries[index].recordedAt;
        if (recordedAt.year == previousMonth.year &&
            recordedAt.month == previousMonth.month) {
          referenceIndex = index;
        }
      }
    } else {
      final cutoff = _subtractMonths(finalEntry.recordedAt, months);
      for (var index = 0; index < finalIndex; index++) {
        if (entries[index].recordedAt.isAfter(cutoff)) break;
        referenceIndex = index;
      }
    }

    if (referenceIndex < 0) return null;

    final reference = entries[referenceIndex];
    var income = 0.0;
    for (var index = referenceIndex + 1; index <= finalIndex; index++) {
      income += entries[index].income;
    }

    return finalEntry.consideredValue - reference.consideredValue + income;
  }

  DateTime _subtractMonths(DateTime date, int months) {
    final targetMonth = DateTime(date.year, date.month - months);
    final lastDay = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;

    return DateTime(
      targetMonth.year,
      targetMonth.month,
      day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  List<InvestmentCategoryReport> _buildCategoryReports({
    required List<InvestmentAsset> assets,
    required List<InvestmentCategory> categories,
    required List<InvestmentEntry> entries,
    required List<DateTime> months,
  }) {
    final sortedEntries = _sortedEntries(entries);
    final reports = <InvestmentCategoryReport>[];

    for (final category in categories) {
      final categoryAssets = assets.where((a) => a.categoryId == category.id);
      final metrics = <InvestmentAssetMetrics>[];

      for (final asset in categoryAssets) {
        final assetEntries =
            sortedEntries.where((entry) => entry.assetId == asset.id).toList();
        final data = _periodData(asset, assetEntries, months);
        if (data == null) continue;
        metrics.add(data);
      }

      if (metrics.isEmpty) continue;

      final categoryTotal = metrics.fold<double>(
        0,
        (sum, metric) => sum + metric.currentValue,
      );
      reports.add(
        InvestmentCategoryReport(
          category: category,
          assets: metrics
              .map(
                (metric) => InvestmentAssetMetrics(
                  asset: metric.asset,
                  currentValue: metric.currentValue,
                  added: metric.added,
                  removed: metric.removed,
                  updatedAt: metric.updatedAt,
                  proportion: categoryTotal == 0
                      ? 0
                      : metric.currentValue / categoryTotal,
                  periodEarnings: metric.periodEarnings,
                  growthRelation: metric.growthRelation,
                  totalIncome: metric.totalIncome,
                  incomeToValueRatio: metric.incomeToValueRatio,
                  monthlyEarnings: metric.monthlyEarnings,
                  monthlyReturnRates: metric.monthlyReturnRates,
                ),
              )
              .toList(),
        ),
      );
    }

    return reports;
  }

  InvestmentAssetMetrics? _periodData(
    InvestmentAsset asset,
    List<InvestmentEntry> entries,
    List<DateTime> months,
  ) {
    final baseline = _valueBefore(entries, months.first);
    final endExclusive = DateTime(months.last.year, months.last.month + 1);
    final currentEntry = _latestEntryBefore(entries, endExclusive);
    if (currentEntry == null) return null;

    double? previous = baseline;
    var totalIncome = 0.0;
    var totalAdded = 0.0;
    var totalRemoved = 0.0;
    final monthlyEarnings = <double?>[];
    final monthlyReturnRates = <double?>[];
    final values = <double?>[];

    for (final month in months) {
      final monthEntries = _entriesInMonth(entries, month);
      if (monthEntries.isEmpty) {
        monthlyEarnings.add(null);
        monthlyReturnRates.add(null);
        values.add(null);
        continue;
      }

      final income =
          monthEntries.fold<double>(0, (sum, entry) => sum + entry.income);
      totalAdded +=
          monthEntries.fold<double>(0, (sum, entry) => sum + entry.added);
      totalRemoved +=
          monthEntries.fold<double>(0, (sum, entry) => sum + entry.removed);
      totalIncome += income;
      final value = _lastEntry(monthEntries).consideredValue;
      final referenceValue = previous;
      final monthlyEarning =
          referenceValue == null ? income : value + income - referenceValue;
      monthlyEarnings.add(monthlyEarning);
      monthlyReturnRates.add(
        referenceValue == null || referenceValue == 0
            ? null
            : monthlyEarning / referenceValue,
      );
      values.add(value);
      previous = value;
    }

    final presentValues = values.whereType<double>().toList();
    final currentValue = currentEntry.consideredValue;
    final firstValue = presentValues.isEmpty ? null : presentValues.first;
    final growthRelation =
        presentValues.length < 2 || firstValue == null || firstValue == 0
            ? null
            : (currentValue - firstValue) / firstValue;

    return InvestmentAssetMetrics(
      asset: asset,
      currentValue: currentValue,
      added: totalAdded,
      removed: totalRemoved,
      updatedAt: currentEntry.recordedAt,
      proportion: 0,
      periodEarnings:
          monthlyEarnings.fold<double>(0, (sum, value) => sum + (value ?? 0)),
      growthRelation: growthRelation,
      totalIncome: totalIncome,
      incomeToValueRatio: currentValue == 0 ? null : totalIncome / currentValue,
      monthlyEarnings: monthlyEarnings,
      monthlyReturnRates: monthlyReturnRates,
    );
  }

  List<InvestmentMonthCategoryReport> _buildMonthCategoryReports({
    required List<InvestmentAsset> assets,
    required List<InvestmentCategory> categories,
    required List<InvestmentEntry> entries,
    required DateTime month,
  }) {
    final sortedEntries = _sortedEntries(entries);
    final reports = <InvestmentMonthCategoryReport>[];
    final previousMonth = DateTime(month.year, month.month - 1);

    for (final category in categories) {
      final metrics = <InvestmentMonthAssetMetrics>[];
      final previousMonthMetrics = <InvestmentMonthAssetMetrics>[];

      for (final asset in assets.where((a) => a.categoryId == category.id)) {
        final assetEntries =
            sortedEntries.where((entry) => entry.assetId == asset.id).toList();
        final data = _monthData(asset, assetEntries, month);
        if (data != null) metrics.add(data);

        final previousMonthData =
            _monthData(asset, assetEntries, previousMonth);
        if (previousMonthData != null) {
          previousMonthMetrics.add(previousMonthData);
        }
      }

      if (metrics.isEmpty) continue;

      reports.add(
        InvestmentMonthCategoryReport(
          category: category,
          assets: metrics,
          previousMonthAssets: previousMonthMetrics,
        ),
      );
    }

    return reports;
  }

  InvestmentMonthAssetMetrics? _monthData(
    InvestmentAsset asset,
    List<InvestmentEntry> entries,
    DateTime month,
  ) {
    final monthEntries = _entriesInMonth(entries, month);
    if (monthEntries.isEmpty) return null;

    final baseline = _valueBefore(entries, month);
    final income =
        monthEntries.fold<double>(0, (sum, entry) => sum + entry.income);
    final currentEntry = _lastEntry(monthEntries);
    final value = currentEntry.consideredValue;
    final earnings = baseline == null ? income : value + income - baseline;

    return InvestmentMonthAssetMetrics(
      asset: asset,
      currentValue: value,
      added: monthEntries.fold<double>(0, (sum, entry) => sum + entry.added),
      removed:
          monthEntries.fold<double>(0, (sum, entry) => sum + entry.removed),
      updatedAt: currentEntry.recordedAt,
      earnings: earnings,
      monthlyReturnRate:
          baseline == null || baseline == 0 ? null : earnings / baseline,
      growthRelation: baseline == null || baseline == 0
          ? null
          : (value - baseline) / baseline,
      income: income,
      incomeToValueRatio: value == 0 ? null : income / value,
    );
  }

  _MonthTotals _totalsForMonth(
    DateTime month,
    List<InvestmentEntry> entries,
  ) {
    final monthEntries = _entriesInMonth(entries, month);
    if (monthEntries.isEmpty) return const _MonthTotals.empty();

    final lastByAsset = <String, InvestmentEntry>{};
    var income = 0.0;
    var added = 0.0;
    var removed = 0.0;

    for (final entry in monthEntries) {
      income += entry.income;
      added += entry.added;
      removed += entry.removed;

      final current = lastByAsset[entry.assetId];
      if (current == null || entry.recordedAt.isAfter(current.recordedAt)) {
        lastByAsset[entry.assetId] = entry;
      }
    }

    final total = lastByAsset.values.fold<double>(
      0,
      (sum, entry) => sum + entry.consideredValue,
    );
    final totalGross = lastByAsset.values.fold<double>(
      0,
      (sum, entry) => sum + entry.value,
    );

    return _MonthTotals(
      totalConsidered: total,
      totalGross: totalGross,
      income: income,
      added: added,
      removed: removed,
    );
  }

  List<InvestmentEntry> _entriesInMonth(
    List<InvestmentEntry> entries,
    DateTime month,
  ) {
    return entries
        .where((entry) =>
            entry.recordedAt.year == month.year &&
            entry.recordedAt.month == month.month)
        .toList();
  }

  double? _valueBefore(List<InvestmentEntry> entries, DateTime month) {
    final latest = _latestEntryBefore(
      entries,
      DateTime(month.year, month.month),
    );
    return latest?.consideredValue;
  }

  InvestmentEntry? _latestEntryBefore(
    List<InvestmentEntry> entries,
    DateTime endExclusive,
  ) {
    InvestmentEntry? latest;
    for (final entry in entries) {
      if (!entry.recordedAt.isBefore(endExclusive)) continue;
      if (latest == null || entry.recordedAt.isAfter(latest.recordedAt)) {
        latest = entry;
      }
    }
    return latest;
  }

  InvestmentEntry _lastEntry(List<InvestmentEntry> entries) {
    var latest = entries.first;
    for (final entry in entries) {
      if (entry.recordedAt.isAfter(latest.recordedAt)) latest = entry;
    }
    return latest;
  }

  List<InvestmentEntry> _sortedEntries(List<InvestmentEntry> entries) {
    final sorted = [...entries];
    sorted.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return sorted;
  }

  DateTime? _earliestMonth(List<InvestmentEntry> entries) {
    if (entries.isEmpty) return null;
    var earliest = entries.first.recordedAt;
    for (final entry in entries) {
      if (entry.recordedAt.isBefore(earliest)) earliest = entry.recordedAt;
    }
    return DateTime(earliest.year, earliest.month);
  }

  List<DateTime> _monthsBetween(DateTime start, DateTime end) {
    final months = <DateTime>[];
    var cursor = DateTime(start.year, start.month);
    final last = DateTime(end.year, end.month);
    while (!cursor.isAfter(last)) {
      months.add(cursor);
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    return months;
  }
}

class _MonthTotals {
  final double totalConsidered;
  final double totalGross;
  final double income;
  final double added;
  final double removed;

  const _MonthTotals({
    required this.totalConsidered,
    required this.totalGross,
    required this.income,
    required this.added,
    required this.removed,
  });

  const _MonthTotals.empty()
      : totalConsidered = 0,
        totalGross = 0,
        income = 0,
        added = 0,
        removed = 0;
}
