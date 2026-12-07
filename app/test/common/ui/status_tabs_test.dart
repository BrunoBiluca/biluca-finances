import 'package:biluca_financas/common/ui/status_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Filter { all, active, discontinued }

void main() {
  testWidgets('renders counted tabs with theme-aware selected states',
      (tester) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    );
    var selected = _Filter.all;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 700,
              child: StatusTabs<_Filter>(
                options: const [
                  StatusTabOption(
                    key: Key('all-status-tab'),
                    value: _Filter.all,
                    label: 'Todas',
                    count: 4,
                  ),
                  StatusTabOption(
                    key: Key('active-status-tab'),
                    value: _Filter.active,
                    label: 'Ativas',
                    count: 3,
                  ),
                  StatusTabOption(
                    key: Key('discontinued-status-tab'),
                    value: _Filter.discontinued,
                    label: 'Descontinuadas',
                    count: 1,
                  ),
                ],
                selected: selected,
                onChanged: (value) => setState(() => selected = value),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Todas (4)'), findsOneWidget);
    expect(find.text('Ativas (3)'), findsOneWidget);
    expect(find.text('Descontinuadas (1)'), findsOneWidget);
    expect(
      _pillDecoration(tester, const Key('all-status-tab')).color,
      theme.colorScheme.surfaceContainerHigh,
    );
    expect(
      _pillText(tester, const Key('all-status-tab')).style?.color,
      theme.colorScheme.primary,
    );
    expect(
      _pillDecoration(tester, const Key('active-status-tab')).color,
      Colors.transparent,
    );
    expect(
      _pillText(tester, const Key('active-status-tab')).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );

    await tester.tap(find.byKey(const Key('active-status-tab')));
    await tester.pump();

    expect(
      _pillDecoration(tester, const Key('active-status-tab')).color,
      theme.colorScheme.surfaceContainerHigh,
    );
    expect(
      _pillDecoration(tester, const Key('all-status-tab')).color,
      Colors.transparent,
    );
  });

  testWidgets('wraps tabs when horizontal space is limited', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 260,
            child: StatusTabs<_Filter>(
              options: const [
                StatusTabOption(
                  key: Key('first-tab'),
                  value: _Filter.all,
                  label: 'Todas as categorias de investimento',
                  count: 4,
                ),
                StatusTabOption(
                  key: Key('second-tab'),
                  value: _Filter.active,
                  label: 'Categorias de investimento ativas',
                  count: 3,
                ),
                StatusTabOption(
                  key: Key('third-tab'),
                  value: _Filter.discontinued,
                  label: 'Categorias descontinuadas',
                  count: 1,
                ),
              ],
              selected: _Filter.all,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byKey(const Key('second-tab'))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('first-tab'))).dy),
    );
  });
}

BoxDecoration _pillDecoration(WidgetTester tester, Key key) {
  final container = tester.widget<Container>(
    find.descendant(
      of: find.byKey(key),
      matching: find.byType(Container),
    ),
  );
  return container.decoration! as BoxDecoration;
}

Text _pillText(WidgetTester tester, Key key) {
  return tester.widget<Text>(
    find.descendant(
      of: find.byKey(key),
      matching: find.byType(Text),
    ),
  );
}
