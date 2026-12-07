import 'package:biluca_financas/app/investments_control/investments_control_page.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_bloc.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../_helpers/investments_test_support.dart';
import '../../_mocks/fake_investments_repo.dart';

void main() {
  final getIt = GetIt.instance;
  late FakeInvestmentsRepo repo;

  const fixedIncome = InvestmentCategory(id: 'cat-rf', name: 'Renda Fixa');

  setUp(() async {
    await getIt.reset();
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [fixedIncome],
        assets: [
          InvestmentAsset(
            id: 'lca',
            name: 'LCA Agrolend',
            categoryId: 'cat-rf',
            maturity: null,
            isActive: true,
            hasIncome: false,
            createdAt: DateTime(2025, 1, 1),
          ),
        ],
      );

    getIt.registerFactory<InvestmentsControlBloc>(
      () => InvestmentsControlBloc(
        repo: repo,
        now: () => DateTime(2026, 9, 20),
      ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> openForm(WidgetTester tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.byKey(const Key('new-investment-button')));
    await flushInvestments(tester);
  }

  testWidgets('creates an investment with a new category', (tester) async {
    await openForm(tester);

    await tester.enterText(
      find.byKey(const Key('asset-form-name')),
      'Tesouro IPCA+ 2029',
    );
    await tester.enterText(
      find.byKey(const Key('asset-form-category')),
      'Tesouro Direto',
    );
    await tester.tap(find.byKey(const Key('asset-form-income')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('asset-form-save')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    expect(find.text('Tesouro IPCA+ 2029'), findsOneWidget);
    final created = repo.assets.firstWhere(
      (asset) => asset.name == 'Tesouro IPCA+ 2029',
    );
    expect(created.hasIncome, isTrue);
    expect(created.isActive, isTrue);
    expect(
      repo.categories.map((category) => category.name),
      contains('Tesouro Direto'),
    );
  });

  testWidgets('reuses an existing category', (tester) async {
    await openForm(tester);

    await tester.enterText(
      find.byKey(const Key('asset-form-name')),
      'CDB Inter',
    );
    await tester.enterText(find.byKey(const Key('asset-form-category')), 'Renda Fixa');
    await tester.tap(find.byKey(const Key('asset-form-save')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    final created =
        repo.assets.firstWhere((asset) => asset.name == 'CDB Inter');
    expect(created.categoryId, fixedIncome.id);
    expect(repo.categories, hasLength(1));
  });

  testWidgets('requires a name before saving', (tester) async {
    await openForm(tester);

    await tester.enterText(
      find.byKey(const Key('asset-form-category')),
      'Renda Fixa',
    );
    await tester.tap(find.byKey(const Key('asset-form-save')));
    await tester.pump();

    expect(find.text('Informe o nome do investimento'), findsOneWidget);
    expect(repo.assets, hasLength(1));
  });

  testWidgets('requires a category before saving', (tester) async {
    await openForm(tester);

    await tester.enterText(
      find.byKey(const Key('asset-form-name')),
      'Novo ativo',
    );
    await tester.tap(find.byKey(const Key('asset-form-save')));
    await tester.pump();

    expect(find.text('Informe a categoria'), findsOneWidget);
    expect(repo.assets, hasLength(1));
  });

  testWidgets('edits an investment', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    await tester.tap(find.byKey(const Key('investment-edit-lca')));
    await flushInvestments(tester);

    await tester.enterText(
      find.byKey(const Key('asset-form-name')),
      'LCA Agrolend 2027',
    );
    await tester.tap(find.byKey(const Key('asset-form-active')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('asset-form-save')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    final updated = repo.assets.single;
    expect(updated.name, 'LCA Agrolend 2027');
    expect(updated.isActive, isFalse);
  });
}
