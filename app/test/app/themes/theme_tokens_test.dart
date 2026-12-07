import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/app/themes/theme_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every theme exposes the design tokens', () {
    for (final theme in getAvailableThemes()) {
      final data = theme.build();

      expect(data.extension<AppColors>(), isNotNull,
          reason: '${theme.name} sem AppColors');
      expect(data.extension<AppSpacing>(), isNotNull,
          reason: '${theme.name} sem AppSpacing');
      expect(data.extension<AppColors>()!.investmentSeries, isNotEmpty,
          reason: '${theme.name} sem paleta de investimentos');
    }
  });

  test('chart lines follow the theme brightness', () {
    final dark = getAvailableThemes()
        .firstWhere((theme) => theme.name == "Obsidian Wealth Dark")
        .build();
    final light = getAvailableThemes()
        .firstWhere((theme) => theme.name == "Obsidian Wealth Light")
        .build();

    expect(dark.extension<AppColors>()!.chartGridLine.a, lessThan(1));
    expect(light.extension<AppColors>()!.chartGridLine.a, lessThan(1));
    expect(dark.extension<AppColors>()!.chartGridLine,
        isNot(light.extension<AppColors>()!.chartGridLine));
  });
}
