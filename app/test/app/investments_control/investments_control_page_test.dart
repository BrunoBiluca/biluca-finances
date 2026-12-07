import 'package:biluca_financas/app/investments_control/investments_control_page.dart';
import 'package:biluca_financas/app/investments_control/widgets/investment_asset_entries_modal.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_bloc.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../_helpers/investments_test_support.dart';
import '../../_mocks/fake_investments_repo.dart';

void main() {
  final getIt = GetIt.instance;
  late FakeInvestmentsRepo repo;

  const fixedIncome = InvestmentCategory(id: 'cat-rf', name: 'Renda Fixa');
  const stocks = InvestmentCategory(id: 'cat-stocks', name: 'Ações');

  InvestmentAsset assetOf(
    String id, {
    String name = 'Ativo',
    String categoryId = 'cat-rf',
    bool isActive = true,
    bool hasIncome = false,
    DateTime? maturity,
  }) =>
      InvestmentAsset(
        id: id,
        name: name,
        categoryId: categoryId,
        maturity: maturity,
        isActive: isActive,
        hasIncome: hasIncome,
        createdAt: DateTime(2025, 1, 1),
      );

  setUp(() async {
    await getIt.reset();
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [fixedIncome, stocks],
        assets: [
          assetOf(
            'lca',
            name: 'LCA Agrolend',
            maturity: DateTime(2029, 5, 15),
            hasIncome: true,
          ),
          assetOf(
            'hglg',
            name: 'CSHG Logística',
            categoryId: 'cat-stocks',
            hasIncome: true,
          ),
          assetOf(
            'old',
            name: 'Fundo encerrado',
            isActive: false,
          ),
        ],
        entries: [
          InvestmentEntry(
            id: 'e0',
            assetId: 'lca',
            value: 700,
            recordedAt: DateTime(2025, 9, 10),
          ),
          InvestmentEntry(
            id: 'e3',
            assetId: 'lca',
            value: 900,
            recordedAt: DateTime(2026, 6, 10),
          ),
          InvestmentEntry(
            id: 'e1',
            assetId: 'lca',
            value: 1000,
            recordedAt: DateTime(2026, 8, 10),
          ),
          InvestmentEntry(
            id: 'e2',
            assetId: 'lca',
            value: 1100,
            income: 20,
            recordedAt: DateTime(2026, 9, 10),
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

  testWidgets('lists the active investments by default', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    expect(find.byKey(const Key('investments-control-title')), findsOneWidget);
    expect(find.text('Investimentos ativos (2)'), findsOneWidget);
    expect(find.text('Todos os investimentos (3)'), findsOneWidget);
    expect(find.text('Investimentos descontinuados (1)'), findsOneWidget);

    expect(find.text('LCA Agrolend'), findsOneWidget);
    expect(find.text('CSHG Logística'), findsOneWidget);
    expect(find.text('Fundo encerrado'), findsNothing);
  });

  testWidgets('shows the summary of each investment card', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    final card = find.byKey(const Key('investment-card-lca'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('Renda Fixa')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Ativo')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Valor atual')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('1.100,00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('15/05/2029')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('10/09/2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Mês anterior')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Rendimento 3M')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Rendimento 12M')),
      findsOneWidget,
    );
    final cardRect = tester.getRect(card);
    final statusRect = tester.getRect(
      find.descendant(of: card, matching: find.text('Ativo')),
    );
    expect(statusRect.center.dx, greaterThan(cardRect.center.dx));
    expect(
      statusRect.center.dy,
      lessThan(cardRect.top + cardRect.height / 3),
    );

    final editButton = find.byKey(const Key('investment-edit-lca'));
    final historyButton = find.byKey(const Key('investment-open-entries-lca'));
    final editRect = tester.getRect(editButton);
    final historyRect = tester.getRect(historyButton);
    expect(
        tester.widget<IconButton>(editButton).tooltip, 'Editar investimento');
    expect(editRect.right, lessThanOrEqualTo(historyRect.left));
    expect((editRect.center.dy - historyRect.center.dy).abs(), lessThan(1));
    expect(
      find.descendant(of: card, matching: find.textContaining('120,00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('220,00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('420,00')),
      findsOneWidget,
    );
  });

  testWidgets('lays out asset metrics on narrow screens', (tester) async {
    await pumpInvestmentsPage(
      tester,
      const InvestmentsControlPage(),
      width: 280,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('opens entry history only with the card action button',
      (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    await tester.tap(find.text('LCA Agrolend'));
    await flushInvestments(tester);
    expect(find.byType(InvestmentAssetEntriesModal), findsNothing);

    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);
    expect(find.byType(InvestmentAssetEntriesModal), findsOneWidget);
  });

  testWidgets('indicates investments without entries', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    final card = find.byKey(const Key('investment-card-hglg'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('Sem entradas registradas'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('switches between the state tabs', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    await tester.tap(find.text('Todos os investimentos (3)'));
    await flushInvestments(tester);
    expect(find.text('Fundo encerrado'), findsOneWidget);

    await tester.tap(find.text('Investimentos descontinuados (1)'));
    await flushInvestments(tester);
    expect(find.text('Fundo encerrado'), findsOneWidget);
    expect(find.text('LCA Agrolend'), findsNothing);
  });

  testWidgets('shows an empty state when the tab has no investments',
      (tester) async {
    repo.assets.clear();
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    expect(find.byKey(const Key('investments-control-empty')), findsOneWidget);
  });
}
