import 'package:biluca_financas/app/investments_report/investments_report_page.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_summary_cards.dart';
import 'package:biluca_financas/app/investments_control/investments_control_page.dart';
import 'package:biluca_financas/app/app_layout/app_layout.dart';
import 'package:biluca_financas/app/themes/obsidian_wealth/obsidian_wealth_dark_theme.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_bloc.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_bloc.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/preferences/preferences_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../_helpers/investments_test_support.dart';
import '../../_mocks/fake_investments_repo.dart';

void main() {
  final getIt = GetIt.instance;
  late FakeInvestmentsRepo repo;

  const fixedIncome = InvestmentCategory(id: 'cat-rf', name: 'Renda Fixa');

  InvestmentAsset assetOf(String id, String name) => InvestmentAsset(
        id: id,
        name: name,
        categoryId: 'cat-rf',
        maturity: null,
        isActive: true,
        hasIncome: true,
        createdAt: DateTime(2025, 1, 1),
      );

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<PreferencesService>(
      await PreferencesService.load(),
    );
    repo = FakeInvestmentsRepo()
      ..seed(
        categories: [fixedIncome],
        assets: [
          assetOf('lca', 'LCA Agrolend'),
          assetOf('cdb', 'CDB Inter'),
        ],
        entries: [
          InvestmentEntry(
            id: 'e1',
            assetId: 'lca',
            value: 1000,
            recordedAt: DateTime(2026, 7, 10),
          ),
          InvestmentEntry(
            id: 'e2',
            assetId: 'lca',
            value: 1100,
            income: 20,
            recordedAt: DateTime(2026, 8, 10),
          ),
          InvestmentEntry(
            id: 'e3',
            assetId: 'cdb',
            value: 500,
            recordedAt: DateTime(2026, 8, 12),
          ),
        ],
      );

    getIt.registerFactory<InvestmentsReportBloc>(
      () => InvestmentsReportBloc(
        repo: repo,
        now: () => DateTime(2026, 9, 20),
      ),
    );
    getIt.registerFactory<InvestmentsControlBloc>(
      () => InvestmentsControlBloc(repo: repo),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  InvestmentsReportBloc blocOf(WidgetTester tester) => tester
      .element(find.byKey(const Key('investments-report-title')))
      .read<InvestmentsReportBloc>();

  void expectSummaryCardsHaveSameHeight(WidgetTester tester) {
    final cards = find.descendant(
      of: find.byType(InvestmentSummaryCards),
      matching: find.byType(Card),
    );
    expect(cards, findsNWidgets(7));

    final heights = cards.evaluate().map((element) {
      return tester.getSize(find.byWidget(element.widget)).height;
    }).toSet();
    expect(heights, hasLength(1));
  }

  Future<void> selectMiddleMonthFromChart(WidgetTester tester) async {
    final chart = find.byType(BarChart);
    await tester.ensureVisible(chart);
    await tester.pump();

    final chartRect = tester.getRect(chart);
    final barChart = tester.widget<BarChart>(chart);
    final leftAxisWidth =
        barChart.data.titlesData.leftTitles.sideTitles.reservedSize;
    await tester.tapAt(
      chartRect.center.translate(leftAxisWidth / 2, 0),
    );
    await flushInvestments(tester);
  }

  testWidgets('opens on the last 12 months period', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    expect(find.byKey(const Key('investments-report-title')), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('period-Últimos 12 meses')),
    );
    expect(chip.selected, isTrue);
    expect(find.byKey(const Key('period-2026')), findsOneWidget);
    expect(find.byKey(const Key('period-Tempo Máximo')), findsOneWidget);
  });

  testWidgets('shows the consolidated cards of the period', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    expect(find.text('Total de patrimônio'), findsOneWidget);
    expect(find.text('Total de rendimento'), findsOneWidget);
    expect(find.text('Relação de crescimento'), findsOneWidget);
    expect(find.text('Total investido'), findsOneWidget);
    expect(find.text('Total retirado'), findsOneWidget);
    expect(find.text('Total de aporte'), findsOneWidget);
    expect(find.text('Total de proventos'), findsOneWidget);
  });

  testWidgets('uses the tallest summary card height for every card',
      (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());
    expectSummaryCardsHaveSameHeight(tester);

    await selectMiddleMonthFromChart(tester);
    expectSummaryCardsHaveSameHeight(tester);
  });

  testWidgets('shows the monthly evolution chart', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    expect(find.byKey(const Key('monthly-evolution-chart')), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.byKey(const Key('month-detail-dropdown')), findsNothing);
  });

  testWidgets('switches the report period', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    await tester.tap(find.byKey(const Key('period-2026')));
    await flushInvestments(tester);
    await flushInvestments(tester);

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('period-2026')),
    );
    expect(chip.selected, isTrue);
    expect(blocOf(tester).state.report!.months.first.month, DateTime(2026, 1));
  });

  testWidgets('details a specific month', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    await selectMiddleMonthFromChart(tester);

    expect(
      find.byKey(const Key('investments-report-month-title')),
      findsOneWidget,
    );
    final monthTitle = tester.widget<Text>(
      find.byKey(const Key('investments-report-month-title')),
    );
    expect(monthTitle.data, 'Agosto 2026');
    expect(find.text('Rendimento'), findsOneWidget);
    expect(find.text('Relação com o mês anterior'), findsOneWidget);
    expect(
      find.byKey(const Key('investment-month-table-cat-rf')),
      findsOneWidget,
    );
    expect(find.byType(PieChart), findsOneWidget);
    final lineChart = tester.widget<LineChart>(
      find.byKey(const Key('investment-category-line-chart-cat-rf')),
    );
    expect(lineChart.data.lineBarsData, hasLength(1));
    expect(lineChart.data.lineBarsData.single.spots, hasLength(1));
    expect(
      lineChart.data.lineBarsData.single.spots.single.y,
      closeTo(0.12, 0.0001),
    );
  });

  testWidgets('closes the selected month', (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    await selectMiddleMonthFromChart(tester);

    final closeButton = find.byKey(const Key('selected-month-clear'));
    await tester.ensureVisible(closeButton);
    await tester.pump();

    final gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    final closeButtonCenter = tester.getCenter(closeButton);
    await gesture.addPointer(location: closeButtonCenter);
    await tester.pump();
    await gesture.down(closeButtonCenter);
    await gesture.up();
    await tester.pump();
    await flushInvestments(tester);

    expect(blocOf(tester).state.isMonthView, isFalse);
    expect(tester.takeException(), isNull);
    await gesture.removePointer();
  });

  testWidgets('does not throw when hovering the selected month close button',
      (tester) async {
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    await selectMiddleMonthFromChart(tester);

    final closeButton = find.byKey(const Key('selected-month-clear'));
    await tester.ensureVisible(closeButton);
    await tester.pump();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    final center = tester.getCenter(closeButton);
    await mouse.addPointer(location: center);
    await mouse.moveTo(center);
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });

  testWidgets('shows an empty state without data', (tester) async {
    repo.entries.clear();
    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    expect(find.byKey(const Key('investments-report-empty')), findsOneWidget);
  });

  testWidgets('navigates from the report to investment control',
      (tester) async {
    tester.view
      ..physicalSize = const Size(1200, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    PackageInfo.setMockInitialValues(
      appName: 'Biluca Finanças',
      packageName: 'com.example.biluca_financas',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final router = GoRouter(
      initialLocation: '/investments-report',
      routes: [
        ShellRoute(
          builder: (_, __, child) => AppLayout(child: child),
          routes: [
            GoRoute(
              path: '/investments-report',
              builder: (_, __) => const InvestmentsReportPage(),
            ),
            GoRoute(
              path: '/investments-control',
              builder: (_, __) => const InvestmentsControlPage(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: ObsidianWealthDarkTheme().build(),
        routerConfig: router,
      ),
    );
    await flushInvestments(tester);
    expect(find.byKey(const Key('investments-report-title')), findsOneWidget);

    await tester.tap(find.text('Controle de Investimentos'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('investments-control-title')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the failure with a retry action', (tester) async {
    await getIt.reset();
    getIt.registerFactory<InvestmentsReportBloc>(
      () => InvestmentsReportBloc(repo: _ThrowingRepo()),
    );

    await pumpInvestmentsPage(tester, const InvestmentsReportPage());

    expect(find.byKey(const Key('investments-report-failure')), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });
}

class _ThrowingRepo extends FakeInvestmentsRepo {
  @override
  Future<List<InvestmentAsset>> getAssets() async => throw StateError('boom');
}
