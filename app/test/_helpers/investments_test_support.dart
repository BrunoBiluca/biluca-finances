import 'package:biluca_financas/app/themes/obsidian_wealth/obsidian_wealth_dark_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> flushInvestments(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pump();
}

Future<void> pumpInvestmentsPage(
  WidgetTester tester,
  Widget page, {
  double width = 1280,
  double height = 1000,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? ObsidianWealthDarkTheme().build(),
      home: Scaffold(
        body: SingleChildScrollView(child: page),
      ),
    ),
  );
  await flushInvestments(tester);
  await flushInvestments(tester);
}

VoidCallback? onPressedOf(WidgetTester tester, Key key) {
  final button = tester.widget<ButtonStyleButton>(find.byKey(key));
  return button.onPressed;
}
