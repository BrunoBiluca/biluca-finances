import 'package:biluca_financas/core/investments/bloc/investments_report_bloc.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_events.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_mocks/fake_investments_repo.dart';

void main() {
  late FakeInvestmentsRepo repo;

  final category = const InvestmentCategory(id: 'cat', name: 'Renda Fixa');
  final asset = InvestmentAsset(
    id: 'a',
    name: 'LCA',
    categoryId: 'cat',
    maturity: null,
    isActive: true,
    hasIncome: true,
    createdAt: DateTime(2025, 1, 1),
  );

  InvestmentsReportBloc buildBloc() => InvestmentsReportBloc(
        repo: repo,
        now: () => DateTime(2026, 9, 20),
      );

  setUp(() {
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [category],
        assets: [asset],
        entries: [
          InvestmentEntry(
            id: 'e1',
            assetId: 'a',
            value: 1000,
            recordedAt: DateTime(2025, 11, 10),
          ),
          InvestmentEntry(
            id: 'e2',
            assetId: 'a',
            value: 1200,
            income: 30,
            recordedAt: DateTime(2026, 8, 10),
          ),
        ],
      );
  });

  test('loads the last 12 months by default', () async {
    final bloc = buildBloc();

    bloc.add(const LoadInvestmentReport());
    final state = await bloc.stream.firstWhere((state) => state.report != null);

    expect(state.period, const InvestmentPeriod.last12Months());
    expect(state.report!.months, hasLength(11));
    expect(state.report!.months.first.month, DateTime(2025, 11));
    expect(state.report!.months.last.month, DateTime(2026, 9));
    expect(state.years, containsAll([2026, 2025]));
    expect(state.isMonthView, isFalse);
  });

  test('changes the report period', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestmentReport());
    await bloc.stream.firstWhere((state) => state.report != null);

    bloc.add(const ChangeInvestmentPeriod(InvestmentPeriod.forYear(2025)));
    final state = await bloc.stream.firstWhere(
      (state) => state.period == const InvestmentPeriod.forYear(2025),
    );

    expect(state.report!.months.first.month, DateTime(2025, 1));
    expect(state.report!.months.last.month, DateTime(2025, 12));
  });

  test('covers all time from the first entry', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestmentReport());
    await bloc.stream.firstWhere((state) => state.report != null);

    bloc.add(const ChangeInvestmentPeriod(InvestmentPeriod.allTime()));
    final state = await bloc.stream.firstWhere(
      (state) => state.period == const InvestmentPeriod.allTime(),
    );

    expect(state.report!.months.first.month, DateTime(2025, 11));
  });

  test('selects and clears a specific month', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestmentReport());
    await bloc.stream.firstWhere((state) => state.report != null);

    bloc.add(SelectInvestmentMonth(DateTime(2026, 8, 15)));
    final monthState =
        await bloc.stream.firstWhere((state) => state.isMonthView);

    expect(monthState.selectedMonth, DateTime(2026, 8));
    expect(monthState.monthReport!.summary.totalPatrimony, 1200);

    bloc.add(const ClearInvestmentMonth());
    final cleared = await bloc.stream.firstWhere(
      (state) => !state.isMonthView && state.report != null,
    );

    expect(cleared.selectedMonth, isNull);
  });

  test('keeps the previous month available outside the filtered year',
      () async {
    repo.entries.clear();
    repo.seed(
      entries: [
        InvestmentEntry(
          id: 'november',
          assetId: 'a',
          value: 900,
          recordedAt: DateTime(2025, 11, 10),
        ),
        InvestmentEntry(
          id: 'december',
          assetId: 'a',
          value: 1000,
          recordedAt: DateTime(2025, 12, 10),
        ),
        InvestmentEntry(
          id: 'january',
          assetId: 'a',
          value: 1100,
          recordedAt: DateTime(2026, 1, 10),
        ),
      ],
    );
    final bloc = buildBloc();

    bloc.add(const LoadInvestmentReport());
    await bloc.stream.firstWhere((state) => state.report != null);

    bloc.add(const ChangeInvestmentPeriod(InvestmentPeriod.forYear(2026)));
    await bloc.stream.firstWhere(
      (state) => state.period == const InvestmentPeriod.forYear(2026),
    );
    expect(bloc.state.report!.months.first.month, DateTime(2026, 1));

    bloc.add(SelectInvestmentMonth(DateTime(2026, 1)));
    final monthState =
        await bloc.stream.firstWhere((state) => state.isMonthView);

    expect(
      monthState.monthReport!.categories.single.assets.single.monthlyReturnRate,
      closeTo(0.1, 0.0001),
    );
    expect(
      monthState.monthReport!.categories.single.previousMonthAssets.single
          .monthlyReturnRate,
      closeTo(1 / 9, 0.0001),
    );
  });

  test('reports a failure when loading fails', () async {
    final failingRepo = _ThrowingRepo();
    final bloc = InvestmentsReportBloc(repo: failingRepo);

    bloc.add(const LoadInvestmentReport());
    final state = await bloc.stream.firstWhere(
      (state) => state.failureMessage != null,
    );

    expect(state.failureMessage, contains('Não foi possível carregar'));
    expect(state.isLoading, isFalse);
  });
}

class _ThrowingRepo extends FakeInvestmentsRepo {
  @override
  Future<List<InvestmentAsset>> getAssets() async => throw StateError('boom');
}
