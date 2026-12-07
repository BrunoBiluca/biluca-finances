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

  InvestmentAsset assetOf(
    String id,
    String name, {
    bool isActive = true,
    bool hasIncome = false,
  }) =>
      InvestmentAsset(
        id: id,
        name: name,
        categoryId: 'cat-rf',
        maturity: null,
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
          assetOf('lca', 'LCA Agrolend', hasIncome: true),
          assetOf('cdb', 'CDB Inter'),
          assetOf('old', 'Fundo encerrado', isActive: false),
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

  Future<void> openBatch(
    WidgetTester tester, {
    double width = 1280,
  }) async {
    await pumpInvestmentsPage(
      tester,
      const InvestmentsControlPage(),
      width: width,
    );
    await tester.tap(find.byKey(const Key('batch-entry-button')));
    await flushInvestments(tester);
  }

  testWidgets('lists only the active investments', (tester) async {
    await openBatch(tester);

    final dialog = find.byType(AlertDialog);
    expect(find.byKey(const Key('batch-save')), findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text('LCA Agrolend')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('CDB Inter')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Fundo encerrado')),
      findsNothing,
    );
  });

  testWidgets('opens the batch dialog without layout overflow', (tester) async {
    await openBatch(tester);

    expect(tester.takeException(), isNull);

    final lastField = find.byKey(const Key('batch-income-lca'));
    final batchRow = find.ancestor(
      of: lastField,
      matching: find.byType(Row),
    );
    expect(
      tester.getRect(lastField).right,
      lessThanOrEqualTo(tester.getRect(batchRow.first).right),
    );
  });

  testWidgets('displays the full batch table at wide resolutions',
      (tester) async {
    await openBatch(tester);

    final lastFieldRect =
        tester.getRect(find.byKey(const Key('batch-income-lca')));
    final contentViewport = find.ancestor(
      of: find.byKey(const Key('batch-income-lca')),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.vertical,
      ),
    );

    expect(
      lastFieldRect.right,
      lessThanOrEqualTo(tester.getRect(contentViewport.first).right),
    );
  });

  testWidgets('shows all fields without horizontal clipping on narrow screens',
      (tester) async {
    await openBatch(tester, width: 640);

    final lastField = find.byKey(const Key('batch-income-lca'));
    final contentViewport = find.ancestor(
      of: lastField,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.vertical,
      ),
    );
    final horizontalViewport = find.ancestor(
      of: lastField,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      ),
    );

    expect(horizontalViewport, findsNothing);
    await tester.ensureVisible(lastField);
    await tester.pumpAndSettle();

    final fieldRect = tester.getRect(lastField);
    final viewportRect = tester.getRect(contentViewport.first);
    expect(
      fieldRect.left,
      greaterThanOrEqualTo(viewportRect.left),
    );
    expect(fieldRect.right, lessThanOrEqualTo(viewportRect.right));
    expect(fieldRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the batch fields visible on phone-sized screens',
      (tester) async {
    await openBatch(tester, width: 420);

    final lastField = find.byKey(const Key('batch-income-lca'));
    final contentViewport = find.ancestor(
      of: lastField,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.vertical,
      ),
    );
    await tester.ensureVisible(lastField);
    await tester.pumpAndSettle();

    final fieldRect = tester.getRect(lastField);
    final viewportRect = tester.getRect(contentViewport.first);
    expect(fieldRect.left, greaterThanOrEqualTo(viewportRect.left));
    expect(fieldRect.right, lessThanOrEqualTo(viewportRect.right));
    expect(fieldRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('disables the income field for investments without income',
      (tester) async {
    await openBatch(tester);

    final withIncome =
        tester.widget<TextField>(find.byKey(const Key('batch-income-lca')));
    final withoutIncome =
        tester.widget<TextField>(find.byKey(const Key('batch-income-cdb')));

    expect(withIncome.enabled, isTrue);
    expect(withoutIncome.enabled, isFalse);
  });

  testWidgets('only allows saving when every current value is filled',
      (tester) async {
    await openBatch(tester);

    expect(onPressedOf(tester, const Key('batch-save')), isNull);

    await tester.enterText(find.byKey(const Key('batch-value-lca')), '150000');
    await tester.pump();
    expect(onPressedOf(tester, const Key('batch-save')), isNull);

    await tester.enterText(find.byKey(const Key('batch-value-cdb')), '100000');
    await tester.pump();
    expect(onPressedOf(tester, const Key('batch-save')), isNotNull);
  });

  testWidgets('saves every entry of the batch', (tester) async {
    await openBatch(tester);

    await tester.enterText(find.byKey(const Key('batch-value-lca')), '150000');
    await tester.enterText(find.byKey(const Key('batch-added-lca')), '10000');
    await tester.enterText(find.byKey(const Key('batch-removed-lca')), '5000');
    await tester.enterText(find.byKey(const Key('batch-income-lca')), '2000');
    await tester.enterText(find.byKey(const Key('batch-value-cdb')), '100000');
    await tester.pump();

    await tester.tap(find.byKey(const Key('batch-save')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    expect(repo.entries, hasLength(2));

    final lca = repo.entries.firstWhere((entry) => entry.assetId == 'lca');
    expect(lca.value, 1500);
    expect(lca.added, 100);
    expect(lca.removed, 50);
    expect(lca.income, 20);

    final cdb = repo.entries.firstWhere((entry) => entry.assetId == 'cdb');
    expect(cdb.value, 1000);
    expect(cdb.income, 0);
  });
}
