import 'package:biluca_financas/app/investments_report/widgets/investment_category_section.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_format.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_month_category_section.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_monthly_chart.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_report_cards.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_summary_cards.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_month_snapshot.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/services/investment_report_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = InvestmentReportService();
  final now = DateTime(2026, 9, 20);

  const category = InvestmentCategory(id: 'cat-rf', name: 'Renda Fixa');

  InvestmentAsset assetOf(String id, String name) => InvestmentAsset(
        id: id,
        name: name,
        categoryId: 'cat-rf',
        maturity: null,
        isActive: true,
        hasIncome: true,
        createdAt: DateTime(2025, 1, 1),
      );

  final assets = [assetOf('lca', 'LCA Agrolend'), assetOf('cdb', 'CDB Inter')];
  final entries = [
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
      recordedAt: DateTime(2026, 7, 12),
    ),
    InvestmentEntry(
      id: 'e4',
      assetId: 'cdb',
      value: 550,
      recordedAt: DateTime(2026, 8, 12),
    ),
  ];

  Future<void> pumpSection(WidgetTester tester, Widget widget) async {
    tester.view
      ..physicalSize = const Size(1280, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: Scaffold(body: SingleChildScrollView(child: widget)),
      ),
    );
    await tester.pump();
  }

  group('month tooltip', () {
    test('shows the total, the relation and the earnings', () {
      final lines = investmentMonthTooltipLines(
        InvestmentMonthSnapshot(
          month: DateTime(2026, 8),
          totalConsidered: 1650,
          totalGross: 1800,
          income: 20,
          added: 0,
          removed: 0,
          previousRelation: 0.1,
          earnings: 250,
        ),
      );

      expect(lines.first, 'Agosto 2026');
      expect(lines[1], startsWith('Patrimônio total:'));
      expect(lines[1], contains('1.800,00'));
      expect(lines[2], 'Relação: +10,00%');
      expect(lines[3], contains('250,00'));
    });

    test('omits the relation and earnings without a previous month', () {
      final lines = investmentMonthTooltipLines(
        InvestmentMonthSnapshot(
          month: DateTime(2026, 8),
          totalConsidered: 1650,
          totalGross: 1650,
          income: 20,
          added: 0,
          removed: 0,
          previousRelation: null,
          earnings: null,
        ),
      );

      expect(lines, hasLength(2));
    });
  });

  testWidgets('monthly chart labels every month of the period', (tester) async {
    final months = service.buildSnapshots(
      months: service.monthsFor(
        const InvestmentPeriod.last12Months(),
        now: now,
        entries: entries,
      ),
      entries: entries,
    );
    var selected = <DateTime>[];

    await pumpSection(
      tester,
      InvestmentMonthlyChart(
        months: months,
        selectedMonth: null,
        onSelectMonth: selected.add,
      ),
    );

    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('Ago'), findsOneWidget);
    expect(find.text('Set'), findsOneWidget);
    expect(selected, isEmpty);
  });

  testWidgets('monthly chart bars use gross patrimony values', (tester) async {
    final months = service.buildSnapshots(
      months: [DateTime(2026, 8)],
      entries: [
        InvestmentEntry(
          id: 'gross-bar',
          assetId: 'lca',
          value: 1000,
          added: 100,
          recordedAt: DateTime(2026, 8, 10),
        ),
      ],
    );

    await pumpSection(
      tester,
      InvestmentMonthlyChart(
        months: months,
        selectedMonth: null,
        onSelectMonth: (_) {},
      ),
    );

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.barGroups.single.barRods.single.toY, 1000);
  });

  testWidgets('summary cards show the consolidated values', (tester) async {
    final report = service.buildReport(
      assets: assets,
      categories: [category],
      entries: entries,
      period: const InvestmentPeriod.last12Months(),
      now: now,
    );
    late List<InvestmentSummaryCardData> cards;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        home: Builder(
          builder: (context) {
            cards = investmentPeriodCards(context, report.summary);
            return Scaffold(
              body: SingleChildScrollView(
                child: InvestmentSummaryCards(cards: cards),
              ),
            );
          },
        ),
      ),
    );

    expect(cards, hasLength(8));
    expect(cards[2].label, 'Relação de crescimento');
    expect(cards[3].label, 'Média de rendimento');
    expect(cards[3].value, '+10,00%');
    expect(find.text('Total de patrimônio'), findsOneWidget);
    expect(find.text('Média de rendimento'), findsOneWidget);
    expect(find.text('Total de proventos'), findsOneWidget);
  });

  testWidgets('growth percentages use at least two decimal places',
      (tester) async {
    final growthAssets = [
      assetOf('positive', 'Positivo'),
      assetOf('negative', 'Negativo'),
      assetOf('unchanged', 'Sem alteração'),
      assetOf('large-growth', 'Crescimento alto'),
    ];
    final growthEntries = [
      InvestmentEntry(
        id: 'positive-jul',
        assetId: 'positive',
        value: 100,
        recordedAt: DateTime(2026, 7, 10),
      ),
      InvestmentEntry(
        id: 'positive-aug',
        assetId: 'positive',
        value: 110,
        recordedAt: DateTime(2026, 8, 10),
      ),
      InvestmentEntry(
        id: 'negative-jul',
        assetId: 'negative',
        value: 100,
        recordedAt: DateTime(2026, 7, 10),
      ),
      InvestmentEntry(
        id: 'negative-aug',
        assetId: 'negative',
        value: 99.5,
        recordedAt: DateTime(2026, 8, 10),
      ),
      InvestmentEntry(
        id: 'unchanged-jul',
        assetId: 'unchanged',
        value: 100,
        recordedAt: DateTime(2026, 7, 10),
      ),
      InvestmentEntry(
        id: 'unchanged-aug',
        assetId: 'unchanged',
        value: 100,
        recordedAt: DateTime(2026, 8, 10),
      ),
      InvestmentEntry(
        id: 'large-growth-jul',
        assetId: 'large-growth',
        value: 100,
        recordedAt: DateTime(2026, 7, 10),
      ),
      InvestmentEntry(
        id: 'large-growth-aug',
        assetId: 'large-growth',
        value: 300,
        recordedAt: DateTime(2026, 8, 10),
      ),
    ];
    final report = service.buildReport(
      assets: growthAssets,
      categories: [category],
      entries: growthEntries,
      period: const InvestmentPeriod.last12Months(),
      now: DateTime(2026, 8, 20),
    );
    final monthReport = service.buildMonthReport(
      assets: growthAssets,
      categories: [category],
      entries: growthEntries,
      month: DateTime(2026, 8),
    );

    await pumpSection(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Builder(
            builder: (context) => InvestmentSummaryCards(
              cards: investmentPeriodCards(context, report.summary),
            ),
          ),
          InvestmentCategorySection(
            report: report.categories.single,
            months: report.months.map((month) => month.month).toList(),
          ),
          InvestmentMonthCategorySection(
            report: monthReport.categories.single,
            month: DateTime(2026, 8),
          ),
        ],
      ),
    );

    expect(find.text('+52,38%'), findsWidgets);
    expect(find.text('+10,00%'), findsWidgets);
    expect(find.text('-0,50%'), findsWidgets);
    expect(find.text('0,00%'), findsWidgets);
    expect(find.text('+200,00%'), findsWidgets);
  });

  testWidgets('category section shows the donut, the lines and the table',
      (tester) async {
    final report = service.buildReport(
      assets: assets,
      categories: [category],
      entries: entries,
      period: const InvestmentPeriod.last12Months(),
      now: now,
    );
    final categoryReport = report.categories.single;

    await pumpSection(
      tester,
      InvestmentCategorySection(
        report: categoryReport,
        months: report.months.map((month) => month.month).toList(),
      ),
    );

    expect(find.byKey(const Key('investment-category-cat-rf')), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
    final chart = tester.widget<LineChart>(
      find.byKey(const Key('investment-category-line-chart-cat-rf')),
    );
    expect(chart.data.lineBarsData, hasLength(2));
    expect(chart.data.lineBarsData[0].spots, hasLength(1));
    expect(chart.data.lineBarsData[0].spots.single.y, closeTo(0.12, 0.0001));
    expect(chart.data.lineBarsData[1].spots.single.y, closeTo(0.1, 0.0001));
    expect(chart.data.lineTouchData.enabled, isTrue);
    expect(
      find.text('Rendimento percentual mês a mês por investimento'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('investment-category-table-cat-rf')),
      findsOneWidget,
    );
    expect(find.text('Investimento'), findsOneWidget);
    expect(find.text('Valor adicionado'), findsOneWidget);
    expect(find.text('Valor removido'), findsOneWidget);
    expect(find.text('Data da atualização'), findsOneWidget);
    expect(find.text('Rendimento no período'), findsOneWidget);
    expect(find.text('Provento / Valor'), findsOneWidget);
    expect(find.text('LCA Agrolend'), findsWidgets);
    expect(find.text('CDB Inter'), findsWidgets);
    expect(find.text('66,67%'), findsWidgets);
    expect(find.text('33,33%'), findsWidgets);
  });

  testWidgets('combined line chart tooltip follows theme and omits the month',
      (tester) async {
    final report = service.buildReport(
      assets: assets,
      categories: [category],
      entries: entries,
      period: const InvestmentPeriod.last12Months(),
      now: now,
    );
    const chartKey = Key('investment-category-line-chart-cat-rf');
    final months = report.months.map((month) => month.month).toList();

    await pumpSection(
      tester,
      InvestmentCategorySection(
        report: report.categories.single,
        months: months,
      ),
    );

    await tester.pumpAndSettle();
    final chartFinder = find.byKey(chartKey);
    final chart = tester.widget<LineChart>(chartFinder);
    expect(chart.data.lineTouchData.enabled, isTrue);
    expect(chart.data.minX, 0);
    expect(chart.data.maxX, (months.length - 1).toDouble());
    final touchedSpots = [
      for (var index = 0; index < chart.data.lineBarsData.length; index++)
        LineBarSpot(
          chart.data.lineBarsData[index],
          index,
          chart.data.lineBarsData[index].spots.single,
        ),
    ];
    final tooltipData = chart.data.lineTouchData.touchTooltipData;
    final tooltipItems = tooltipData.getTooltipItems(touchedSpots);
    final theme = Theme.of(tester.element(chartFinder));
    expect(
      tooltipItems.map((item) => item?.text),
      [
        'LCA Agrolend\n+12,00%',
        'CDB Inter\n+10,00%',
      ],
    );
    expect(tooltipData.tooltipPadding.horizontal, greaterThan(32));
    expect(tooltipData.maxContentWidth, greaterThan(120));
    expect(
      tooltipData.getTooltipColor(touchedSpots.first),
      theme.colorScheme.surfaceContainerHighest,
    );
    expect(tooltipItems.first!.textStyle.color, theme.colorScheme.onSurface);

    final chartRect = tester.getRect(chartFinder);
    final leftInset = chart.data.titlesData.leftTitles.sideTitles.reservedSize;
    final augustIndex = months.indexOf(DateTime(2026, 8));
    expect(augustIndex, greaterThanOrEqualTo(0));
    final pointX = chartRect.left +
        leftInset +
        (chartRect.width - leftInset) * augustIndex / (months.length - 1);
    await tester.tapAt(Offset(pointX, chartRect.center.dy));
    await tester.pumpAndSettle();
  });

  testWidgets('month section shows the proportion, return chart and table',
      (tester) async {
    final report = service.buildMonthReport(
      assets: assets,
      categories: [category],
      entries: entries,
      month: DateTime(2026, 8),
    );
    final categoryReport = report.categories.single;

    await pumpSection(
      tester,
      InvestmentMonthCategorySection(
        report: categoryReport,
        month: DateTime(2026, 8),
      ),
    );

    expect(find.byType(PieChart), findsOneWidget);
    final chart = tester.widget<LineChart>(
      find.byKey(const Key('investment-category-line-chart-cat-rf')),
    );
    expect(chart.data.lineBarsData, hasLength(2));
    expect(chart.data.lineBarsData[0].spots.single.y, closeTo(0.12, 0.0001));
    expect(chart.data.lineBarsData[1].spots.single.y, closeTo(0.1, 0.0001));
    expect(chart.data.lineBarsData[0].spots.single.x, 1);
    expect(find.text('Jul'), findsOneWidget);
    expect(find.text('Ago'), findsOneWidget);
    final tooltipItems =
        chart.data.lineTouchData.touchTooltipData.getTooltipItems([
      for (var index = 0; index < chart.data.lineBarsData.length; index++)
        LineBarSpot(
          chart.data.lineBarsData[index],
          index,
          chart.data.lineBarsData[index].spots.single,
        ),
    ]);
    expect(
      tooltipItems.map((item) => item?.text),
      [
        'LCA Agrolend\n+12,00%',
        'CDB Inter\n+10,00%',
      ],
    );
    expect(
      find.byKey(const Key('investment-month-table-cat-rf')),
      findsOneWidget,
    );
    expect(find.text('Rendimento no mês'), findsOneWidget);
    expect(find.text('Valor adicionado'), findsOneWidget);
    expect(find.text('Valor removido'), findsOneWidget);
    expect(find.text('Data da atualização'), findsOneWidget);
    expect(find.text('LCA Agrolend'), findsWidgets);
    expect(find.text('CDB Inter'), findsWidgets);
    expect(find.textContaining('20,00'), findsWidgets);
  });

  testWidgets('month section keeps the proportion when returns are unavailable',
      (tester) async {
    final report = service.buildMonthReport(
      assets: assets,
      categories: [category],
      entries: [
        InvestmentEntry(
          id: 'without-baseline',
          assetId: 'lca',
          value: 500,
          recordedAt: DateTime(2026, 8, 10),
        ),
      ],
      month: DateTime(2026, 8),
    );

    await pumpSection(
      tester,
      InvestmentMonthCategorySection(
        report: report.categories.single,
        month: DateTime(2026, 8),
      ),
    );

    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
    expect(
      find.text('Sem rendimento percentual disponível nestes meses.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('investment-month-table-cat-rf')),
      findsOneWidget,
    );
  });

  testWidgets('month line chart shows selected and previous month rates',
      (tester) async {
    final previousOnlyAsset = assetOf('previous-only', 'Anterior');
    final report = service.buildMonthReport(
      assets: [assets.first, previousOnlyAsset],
      categories: [category],
      entries: [
        InvestmentEntry(
          id: 'selected-jun',
          assetId: 'lca',
          value: 1000,
          recordedAt: DateTime(2026, 6, 10),
        ),
        InvestmentEntry(
          id: 'selected-jul',
          assetId: 'lca',
          value: 1100,
          recordedAt: DateTime(2026, 7, 10),
        ),
        InvestmentEntry(
          id: 'selected-aug',
          assetId: 'lca',
          value: 1210,
          recordedAt: DateTime(2026, 8, 10),
        ),
        InvestmentEntry(
          id: 'previous-only-jun',
          assetId: 'previous-only',
          value: 500,
          recordedAt: DateTime(2026, 6, 10),
        ),
        InvestmentEntry(
          id: 'previous-only-jul',
          assetId: 'previous-only',
          value: 600,
          recordedAt: DateTime(2026, 7, 10),
        ),
      ],
      month: DateTime(2026, 8),
    );

    await pumpSection(
      tester,
      InvestmentMonthCategorySection(
        report: report.categories.single,
        month: DateTime(2026, 8),
      ),
    );

    final chart = tester.widget<LineChart>(
      find.byKey(const Key('investment-category-line-chart-cat-rf')),
    );
    expect(chart.data.minX, 0);
    expect(chart.data.maxX, 1);
    expect(chart.data.lineBarsData, hasLength(2));
    expect(chart.data.lineBarsData[0].spots, hasLength(2));
    expect(chart.data.lineBarsData[0].spots[0].x, 0);
    expect(chart.data.lineBarsData[0].spots[0].y, closeTo(0.1, 0.0001));
    expect(chart.data.lineBarsData[0].spots[1].x, 1);
    expect(chart.data.lineBarsData[0].spots[1].y, closeTo(0.1, 0.0001));
    expect(chart.data.lineBarsData[1].spots.single.x, 0);
    expect(chart.data.lineBarsData[1].spots.single.y, closeTo(0.2, 0.0001));
    expect(find.text('Jul'), findsOneWidget);
    expect(find.text('Ago'), findsOneWidget);

    final touchedSpots = [
      for (var index = 0; index < chart.data.lineBarsData.length; index++)
        for (final spot in chart.data.lineBarsData[index].spots)
          LineBarSpot(chart.data.lineBarsData[index], index, spot),
    ];
    final tooltipItems =
        chart.data.lineTouchData.touchTooltipData.getTooltipItems(touchedSpots);
    expect(
      tooltipItems.map((item) => item?.text),
      [
        'LCA Agrolend\n+10,00%',
        'LCA Agrolend\n+10,00%',
        'Anterior\n+20,00%',
      ],
    );

    final pieChart = tester.widget<PieChart>(find.byType(PieChart));
    expect(pieChart.data.sections, hasLength(1));
    expect(
      find.descendant(
        of: find.byKey(const Key('investment-month-table-cat-rf')),
        matching: find.text('Anterior'),
      ),
      findsNothing,
    );
  });
}
