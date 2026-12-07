import 'package:flutter/material.dart';

class AppSpacing extends ThemeExtension<AppSpacing> {
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double cardPadding;
  final double tableRowHeight;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;

  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.cardPadding,
    required this.tableRowHeight,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusPill,
  });

  static const AppSpacing standard = AppSpacing(
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    cardPadding: 20,
    tableRowHeight: 52,
    radiusSm: 4,
    radiusMd: 8,
    radiusLg: 12,
    radiusPill: 9999,
  );

  BorderRadius get borderRadiusSm => BorderRadius.circular(radiusSm);

  BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);

  BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);

  BorderRadius get borderRadiusPill => BorderRadius.circular(radiusPill);

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? cardPadding,
    double? tableRowHeight,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      cardPadding: cardPadding ?? this.cardPadding,
      tableRowHeight: tableRowHeight ?? this.tableRowHeight,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusPill: radiusPill ?? this.radiusPill,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    double lerpValue(double from, double to) => from + (to - from) * t;

    return AppSpacing(
      xs: lerpValue(xs, other.xs),
      sm: lerpValue(sm, other.sm),
      md: lerpValue(md, other.md),
      lg: lerpValue(lg, other.lg),
      xl: lerpValue(xl, other.xl),
      cardPadding: lerpValue(cardPadding, other.cardPadding),
      tableRowHeight: lerpValue(tableRowHeight, other.tableRowHeight),
      radiusSm: lerpValue(radiusSm, other.radiusSm),
      radiusMd: lerpValue(radiusMd, other.radiusMd),
      radiusLg: lerpValue(radiusLg, other.radiusLg),
      radiusPill: lerpValue(radiusPill, other.radiusPill),
    );
  }
}

extension AppSpacingContext on BuildContext {
  AppSpacing get appSpacing =>
      Theme.of(this).extension<AppSpacing>() ?? AppSpacing.standard;
}
