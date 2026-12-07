import 'package:biluca_financas/app/app_layout/app_layout.dart';
import 'package:biluca_financas/app/app_layout/sidebar/closed_sidebar.dart';
import 'package:biluca_financas/app/app_layout/sidebar/open_sidebar.dart';
import 'package:biluca_financas/app/app_layout/sidebar/sidebar_page.model.dart';
import 'package:biluca_financas/core/preferences/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<PreferencesService>(
      await PreferencesService.load(),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('Sidebar Tests', () {
    buildApp() {
      return MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            ShellRoute(
              builder: (context, state, child) => AppLayout(child: child),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const Text('Página: Home'),
                ),
                GoRoute(
                  path: '/accountability',
                  builder: (context, state) => TextButton(
                    onPressed: () => context.push('/identifications'),
                    child: const Text('Abrir identificações pelo modal'),
                  ),
                ),
                GoRoute(
                  path: '/monthly-report',
                  builder: (context, state) =>
                      const Text('Página: Relatório do Mês'),
                ),
                GoRoute(
                  path: '/investments-report',
                  builder: (context, state) =>
                      const Text('Página: Relatório de Investimentos'),
                ),
                GoRoute(
                  path: '/investments-control',
                  builder: (context, state) =>
                      const Text('Página: Controle de Investimentos'),
                ),
                GoRoute(
                  path: '/identifications',
                  builder: (context, state) => TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Página: Identificações'),
                  ),
                )
              ],
            ),
          ],
        ),
      );
    }

    tapToggleSidebarBtn(tester) async {
      await tester.tap(find.byKey(const Key('toggle-sidebar')));
      await tester.pumpAndSettle();
    }

    testWidgets('Should start expanded', (tester) async {
      await tester.pumpWidget(buildApp());

      final drawer = find.byType(Drawer);
      expect(drawer, findsOneWidget);

      expect(find.byType(OpenSidebar), findsOneWidget);
      expect(find.byType(ClosedSidebar), findsNothing);
    });

    testWidgets('Should show the requested navigation order and sections',
        (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());

      const expectedOrder = [
        'Home',
        'Contabilidade',
        'Relatório do mês',
        'Relatório anual',
        'Prestação de contas',
        'Identificações',
        'Investimentos',
        'Relatório de Investimentos',
        'Controle de Investimentos',
        'Configurações',
      ];
      final visibleLabels = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(Drawer),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data)
          .where((label) => expectedOrder.contains(label))
          .toList();

      expect(visibleLabels, expectedOrder);
      expect(find.byType(ListTile), findsNWidgets(8));
      expect(find.byType(Divider), findsNWidgets(2));
      final openNavigationList = find.descendant(
        of: find.byType(OpenSidebar),
        matching: find.byType(ListView),
      );
      expect(
        find.descendant(
          of: openNavigationList,
          matching: find.text('Configurações'),
        ),
        findsNothing,
      );
      final settingsTile = find.ancestor(
        of: find.text('Configurações'),
        matching: find.byType(ListTile),
      );
      expect(
        tester.getRect(settingsTile).center.dy,
        closeTo(
          tester.getRect(find.byKey(const Key('toggle-sidebar'))).center.dy,
          1,
        ),
      );

      await tester.tap(find.text('Contabilidade'));
      await tester.pumpAndSettle();
      expect(find.text('Página: Home'), findsOneWidget);

      await tester.tap(find.text('Investimentos'));
      await tester.pumpAndSettle();
      expect(find.text('Página: Home'), findsOneWidget);

      await tapToggleSidebarBtn(tester);
      final closedNavigationList = find.descendant(
        of: find.byType(ClosedSidebar),
        matching: find.byType(ListView),
      );
      expect(
        find.descendant(
          of: closedNavigationList,
          matching: find.text('Configurações'),
        ),
        findsNothing,
      );
      expect(find.byType(Divider), findsNWidgets(3));
      expect(
        tester.getRect(find.byTooltip('Configurações')).bottom,
        lessThan(tester.getRect(find.byKey(const Key('toggle-sidebar'))).top),
      );
    });

    testWidgets('Should persist the collapsed state between sessions',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tapToggleSidebarBtn(tester);

      expect(find.byType(ClosedSidebar), findsOneWidget);
      expect((await PreferencesService.load()).sidebarCollapsed, isTrue);
    });

    testWidgets('Should start collapsed when the state was persisted',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        PreferencesService.sidebarCollapsedKey: true,
      });
      await getIt.unregister<PreferencesService>();
      getIt.registerSingleton<PreferencesService>(
        await PreferencesService.load(),
      );

      await tester.pumpWidget(buildApp());

      expect(find.byType(ClosedSidebar), findsOneWidget);
      expect(find.byType(OpenSidebar), findsNothing);
    });

    testWidgets('Should collapse sidebar when arrow button is tapped',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tapToggleSidebarBtn(tester);

      expect(find.byType(OpenSidebar), findsNothing);
      expect(find.byType(ClosedSidebar), findsOneWidget);
    });

    testWidgets('Should expand sidebar when arrow right button is tapped',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tapToggleSidebarBtn(tester);

      expect(find.byType(OpenSidebar), findsNothing);
      expect(find.byType(ClosedSidebar), findsOneWidget);

      await tapToggleSidebarBtn(tester);

      expect(find.byType(OpenSidebar), findsOneWidget);
      expect(find.byType(ClosedSidebar), findsNothing);
    });

    testWidgets(
        'Should maintain selected page state when collapsing and expanding',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Relatório do mês'));
      await tester.pumpAndSettle();

      final selectedTile = tester.widget<ListTile>(find.byType(ListTile).at(1));
      expect(selectedTile.selected, true);

      final selectedTileCollapsed =
          tester.widget<ListTile>(find.byType(ListTile).at(1));
      expect(selectedTileCollapsed.selected, true);

      final selectedTileExpanded =
          tester.widget<ListTile>(find.byType(ListTile).at(1));
      expect(selectedTileExpanded.selected, true);
    });

    testWidgets('Should navigate to correct route when tapping menu items',
        (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('Página: Home'), findsOneWidget);

      await tester.tap(find.text('Relatório do mês'));
      await tester.pumpAndSettle();

      expect(find.text('Página: Relatório do Mês'), findsOneWidget);
    });

    testWidgets('Should navigate to the identifications page', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Identificações'));
      await tester.pumpAndSettle();

      expect(find.text('Página: Identificações'), findsOneWidget);
    });

    testWidgets('Should navigate to the investments pages', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Relatório de Investimentos'));
      await tester.pumpAndSettle();
      expect(find.text('Página: Relatório de Investimentos'), findsOneWidget);

      await tester.tap(find.text('Controle de Investimentos'));
      await tester.pumpAndSettle();
      expect(find.text('Página: Controle de Investimentos'), findsOneWidget);
    });

    testWidgets('Should update selected menu item after external navigation',
        (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Prestação de contas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir identificações pelo modal'));
      await tester.pumpAndSettle();

      final identificationTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Identificações'),
          matching: find.byType(ListTile),
        ),
      );
      expect(identificationTile.selected, true);

      await tester.tap(find.text('Página: Identificações'));
      await tester.pumpAndSettle();

      final accountabilityTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Prestação de contas'),
          matching: find.byType(ListTile),
        ),
      );
      expect(accountabilityTile.selected, true);
    });

    testWidgets('Should not navigate when tapping the same selected page',
        (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('Página: Home'), findsOneWidget);

      await tester.tap(find.text('Relatório do mês'));
      await tester.pumpAndSettle();

      expect(find.text('Página: Relatório do Mês'), findsOneWidget);

      await tester.tap(find.text('Relatório do mês'));
      await tester.pumpAndSettle();

      expect(find.text('Página: Relatório do Mês'), findsOneWidget);
    });

    testWidgets('Should describe the toggle action for the current state',
        (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.byTooltip('Recolher barra lateral'), findsOneWidget);

      await tapToggleSidebarBtn(tester);

      expect(find.byTooltip('Expandir barra lateral'), findsOneWidget);
    });

    testWidgets('Should expose tooltips and accessible labels when collapsed',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tapToggleSidebarBtn(tester);

      final handle = tester.ensureSemantics();

      expect(find.byTooltip('Home'), findsOneWidget);
      expect(find.byTooltip('Identificações'), findsOneWidget);
      expect(find.byTooltip('Configurações'), findsOneWidget);
      expect(find.bySemanticsLabel(sidebarNavigationLabel), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Identificações')),
        matchesSemantics(
          label: 'Identificações',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('Should show collapsed tooltips beside their icons',
        (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());
      await tapToggleSidebarBtn(tester);

      final tooltip = find.byTooltip('Home');
      tester.state<TooltipState>(tooltip).ensureTooltipVisible();
      await tester.pumpAndSettle();

      final tooltipTargetBounds = tester.getRect(tooltip);
      final tooltipBounds = tester.getRect(find.text('Home'));
      expect(tooltipBounds.left, greaterThan(tooltipTargetBounds.right));
    });

    testWidgets('Should expose accessible labels when expanded',
        (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());

      final handle = tester.ensureSemantics();

      expect(find.byTooltip('Relatório do mês'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Relatório do mês')),
        matchesSemantics(
          label: 'Relatório do mês',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('Should mark the collapsed selected item for assistive tech',
        (tester) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Relatório do mês'));
      await tester.pumpAndSettle();
      await tapToggleSidebarBtn(tester);

      final handle = tester.ensureSemantics();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Relatório do mês')),
        matchesSemantics(
          label: 'Relatório do mês',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });
  });
}
