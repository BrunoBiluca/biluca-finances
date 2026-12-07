import 'package:biluca_financas/core/investments/bloc/investments_control_bloc.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_events.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_states.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_batch_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_mocks/fake_investments_repo.dart';

void main() {
  late FakeInvestmentsRepo repo;

  final category = const InvestmentCategory(id: 'cat', name: 'Renda Fixa');

  InvestmentAsset assetOf(
    String id, {
    bool isActive = true,
    bool hasIncome = true,
  }) =>
      InvestmentAsset(
        id: id,
        name: 'Ativo $id',
        categoryId: 'cat',
        maturity: null,
        isActive: isActive,
        hasIncome: hasIncome,
        createdAt: DateTime(2025, 1, 1),
      );

  InvestmentsControlBloc buildBloc() => InvestmentsControlBloc(
        repo: repo,
        now: () => DateTime(2026, 9, 20),
      );

  setUp(() {
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [category],
        assets: [
          assetOf('a'),
          assetOf('b', isActive: false),
        ],
        entries: [
          InvestmentEntry(
            id: 'entry-a',
            assetId: 'a',
            value: 1000,
            recordedAt: DateTime(2026, 8, 10),
          ),
        ],
      );
  });

  test('loads the assets with their summaries', () async {
    final bloc = buildBloc();

    bloc.add(const LoadInvestments());
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<InvestmentsControlState>(
          (state) =>
              !state.isLoading &&
              state.summaries.length == 2 &&
              state.categories.single.id == 'cat',
        ),
      ),
    );
  });

  test('opens in the active tab and filters by asset state', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    expect(bloc.state.tab, InvestmentsTab.active);
    expect(bloc.state.visibleSummaries.map((s) => s.asset.id), ['a']);

    bloc.add(const ChangeInvestmentsTab(InvestmentsTab.discontinued));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.visibleSummaries.map((s) => s.asset.id), ['b']);

    bloc.add(const ChangeInvestmentsTab(InvestmentsTab.all));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.visibleSummaries.map((s) => s.asset.id), ['a', 'b']);
  });

  test('creates an asset and its category', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      const CreateInvestmentAsset(
        name: 'Tesouro IPCA+',
        categoryName: 'Tesouro Direto',
        hasIncome: false,
      ),
    );

    final state = await bloc.stream.firstWhere(
      (state) => state.summaries.any((s) => s.asset.name == 'Tesouro IPCA+'),
    );

    final created = state.summaries
        .firstWhere((summary) => summary.asset.name == 'Tesouro IPCA+');
    expect(created.category?.name, 'Tesouro Direto');
    expect(created.asset.hasIncome, isFalse);
    expect(repo.categories.map((c) => c.name), contains('Tesouro Direto'));
  });

  test('updates an asset', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      const UpdateInvestmentAsset(
        assetId: 'a',
        name: 'Ativo renomeado',
        categoryName: 'Renda Fixa',
        isActive: false,
        hasIncome: true,
      ),
    );

    final state = await bloc.stream.firstWhere(
      (state) => state.summaries
          .any((summary) => summary.asset.name == 'Ativo renomeado'),
    );

    final updated =
        state.summaries.firstWhere((summary) => summary.asset.id == 'a');
    expect(updated.asset.isActive, isFalse);
  });

  test('refuses to save a batch with a missing value', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      SaveBatchEntries(
        entries: [
          InvestmentBatchEntry(asset: assetOf('a')),
          InvestmentBatchEntry(asset: assetOf('c'), value: 10),
        ],
        recordedAt: DateTime(2026, 9, 30),
      ),
    );

    final state = await bloc.stream.firstWhere(
      (state) => state.failureMessage != null,
    );

    expect(state.failureMessage, contains('valor atual'));
    expect(repo.entries, hasLength(1));
  });

  test('saves every batch entry when the batch is complete', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      SaveBatchEntries(
        entries: [
          InvestmentBatchEntry(asset: assetOf('a'), value: 1200, income: 10),
          InvestmentBatchEntry(asset: assetOf('b'), value: 300, income: 20),
        ],
        recordedAt: DateTime(2026, 9, 30),
      ),
    );

    await bloc.stream.firstWhere((state) => state.summaries.any(
          (summary) => summary.lastEntry?.value == 300,
        ));

    expect(repo.entries, hasLength(3));
  });

  test('adds a single entry to an asset', () async {
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      AddInvestmentEntry(
        InvestmentEntry(
          id: 'new-entry',
          assetId: 'a',
          value: 1300,
          recordedAt: DateTime(2026, 9, 15),
        ),
      ),
    );

    final state = await bloc.stream.firstWhere(
      (state) => state.summaries
          .any((summary) => summary.lastEntry?.value == 1300),
    );

    expect(state.summaries, hasLength(2));
  });

  test('reports a failure when the repository fails', () async {
    repo.failOnWrite = true;
    final bloc = buildBloc();
    bloc.add(const LoadInvestments());
    await bloc.stream.firstWhere((state) => state.summaries.isNotEmpty);

    bloc.add(
      const CreateInvestmentAsset(
        name: 'Novo ativo',
        categoryName: 'Renda Fixa',
      ),
    );

    final state = await bloc.stream.firstWhere(
      (state) => state.failureMessage != null,
    );

    expect(state.failureMessage, contains('Não foi possível salvar'));
  });

  test('reports a failure when loading fails', () async {
    final failingRepo = _ThrowingInvestmentsRepo();
    final bloc = InvestmentsControlBloc(repo: failingRepo);

    bloc.add(const LoadInvestments());
    final state = await bloc.stream.firstWhere(
      (state) => state.failureMessage != null,
    );

    expect(state.isLoading, isFalse);
    expect(state.failureMessage, contains('Não foi possível carregar'));
  });
}

class _ThrowingInvestmentsRepo extends FakeInvestmentsRepo {
  @override
  Future<List<InvestmentCategory>> getCategories() async =>
      throw StateError('boom');
}
