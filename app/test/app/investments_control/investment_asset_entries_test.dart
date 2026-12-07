import 'package:biluca_financas/app/investments_control/investments_control_page.dart';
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

  InvestmentAsset assetOf(String id,
          {bool isActive = true, bool hasIncome = true}) =>
      InvestmentAsset(
        id: id,
        name: 'Ativo $id',
        categoryId: 'cat-rf',
        maturity: DateTime(2029, 5, 15),
        isActive: isActive,
        hasIncome: hasIncome,
        createdAt: DateTime(2025, 1, 1),
      );

  setUp(() async {
    await getIt.reset();
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [fixedIncome],
        assets: [
          assetOf('lca'),
          assetOf('old', isActive: false),
        ],
        entries: [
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

  testWidgets('opens the entries of the selected investment', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());

    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);

    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('10/08/2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('10/09/2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('R\$\u00A01.100,00')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('add-entry-button')), findsOneWidget);
  });

  testWidgets('adds a new entry to the investment', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);

    await tester.tap(find.byKey(const Key('add-entry-button')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('entry-value')), '130000');
    await tester.enterText(find.byKey(const Key('entry-income')), '1500');
    await tester.pump();
    await tester.tap(find.byKey(const Key('entry-save')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    expect(repo.entries, hasLength(3));
    final created = repo.entries.last;
    expect(created.assetId, 'lca');
    expect(created.value, 1300);
    expect(created.income, 15);
  });

  testWidgets('requires the value of a new entry', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);

    await tester.tap(find.byKey(const Key('add-entry-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('entry-save')));
    await tester.pump();

    expect(find.text('Informe o valor da entrada'), findsOneWidget);
    expect(repo.entries, hasLength(2));
  });

  testWidgets('does not offer a new entry for discontinued investments',
      (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.text('Investimentos descontinuados (1)'));
    await flushInvestments(tester);

    await tester.tap(find.byKey(const Key('investment-open-entries-old')));
    await flushInvestments(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byKey(const Key('add-entry-button')), findsNothing);
  });

  testWidgets('edits an existing entry without changing its identity',
      (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);

    await tester.tap(find.byKey(const Key('entry-edit-e2')));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('entry-value')))
          .controller!
          .text,
      'R\$ 1.100,00',
    );
    await tester.enterText(find.byKey(const Key('entry-value')), '125000');
    await tester.enterText(find.byKey(const Key('entry-added')), '5000');
    await tester.enterText(find.byKey(const Key('entry-income')), '2500');
    await tester.tap(find.byKey(const Key('entry-save')));
    await flushInvestments(tester);

    final updated = repo.entries.singleWhere((entry) => entry.id == 'e2');
    expect(updated.assetId, 'lca');
    expect(updated.value, 1250);
    expect(updated.added, 50);
    expect(updated.income, 25);
    expect(repo.entries, hasLength(2));
  });

  testWidgets('requires confirmation before removing an entry', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.byKey(const Key('investment-open-entries-lca')));
    await flushInvestments(tester);

    await tester.tap(find.byKey(const Key('entry-delete-e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entry-delete-cancel')));
    await tester.pumpAndSettle();
    expect(repo.entries, hasLength(2));

    await tester.tap(find.byKey(const Key('entry-delete-e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entry-delete-confirm')));
    await flushInvestments(tester);

    expect(repo.entries.map((entry) => entry.id), ['e2']);
  });

  testWidgets('allows editing and removing entries of discontinued assets',
      (tester) async {
    repo.entries.add(
      InvestmentEntry(
        id: 'old-entry',
        assetId: 'old',
        value: 500,
        recordedAt: DateTime(2026, 8, 10),
      ),
    );
    await pumpInvestmentsPage(tester, const InvestmentsControlPage());
    await tester.tap(find.text('Investimentos descontinuados (1)'));
    await flushInvestments(tester);
    await tester.tap(find.byKey(const Key('investment-open-entries-old')));
    await flushInvestments(tester);

    expect(find.byKey(const Key('add-entry-button')), findsNothing);
    expect(find.byKey(const Key('entry-edit-old-entry')), findsOneWidget);
    expect(find.byKey(const Key('entry-delete-old-entry')), findsOneWidget);

    await tester.tap(find.byKey(const Key('entry-edit-old-entry')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('entry-value')), '60000');
    await tester.tap(find.byKey(const Key('entry-save')));
    await flushInvestments(tester);
    expect(
      repo.entries.singleWhere((entry) => entry.assetId == 'old').value,
      600,
    );

    await tester.tap(find.byKey(const Key('entry-delete-old-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entry-delete-confirm')));
    await flushInvestments(tester);
    expect(
      repo.entries.where((entry) => entry.assetId == 'old'),
      isEmpty,
    );
  });
}
