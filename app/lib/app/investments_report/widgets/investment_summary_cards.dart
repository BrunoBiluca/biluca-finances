import 'dart:math' as math;

import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:flutter/material.dart';

class InvestmentSummaryCardData {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final String? caption;

  const InvestmentSummaryCardData({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.caption,
  });
}

class InvestmentSummaryCards extends StatelessWidget {
  final List<InvestmentSummaryCardData> cards;

  const InvestmentSummaryCards({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        const minCardWidth = 210.0;
        final columns =
            (constraints.maxWidth / minCardWidth).floor().clamp(1, 4);
        final cardWidth =
            (constraints.maxWidth - spacing.md * (columns - 1)) / columns;
        var cardHeight = 0.0;
        for (final card in cards) {
          final height = _cardHeight(context, card, cardWidth);
          if (height > cardHeight) cardHeight = height;
        }

        return Wrap(
          spacing: spacing.md,
          runSpacing: spacing.md,
          children: [
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _Card(data: card),
              ),
          ],
        );
      },
    );
  }

  double _cardHeight(
    BuildContext context,
    InvestmentSummaryCardData data,
    double cardWidth,
  ) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final direction = Directionality.of(context);
    final cardMargin =
        theme.cardTheme.margin?.resolve(direction) ?? const EdgeInsets.all(4);
    final contentWidth =
        cardWidth - cardMargin.horizontal - spacing.cardPadding * 2;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final valueStyle =
        theme.textTheme.displaySmall?.copyWith(color: data.color);
    final captionStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final labelHeight = _textHeight(
      context,
      data.label,
      labelStyle,
      contentWidth - 18 - spacing.sm,
    );
    final valueHeight = _textHeight(
      context,
      data.value,
      valueStyle,
      contentWidth,
    );
    final captionHeight = data.caption == null
        ? 0.0
        : _textHeight(context, data.caption!, captionStyle, contentWidth);

    return cardMargin.vertical +
        spacing.cardPadding * 2 +
        (labelHeight > 18 ? labelHeight : 18) +
        spacing.sm +
        valueHeight +
        (data.caption == null ? 0 : spacing.xs + captionHeight);
  }

  double _textHeight(
    BuildContext context,
    String text,
    TextStyle? style,
    double maxWidth,
  ) {
    final defaultStyle = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(text: text, style: style ?? defaultStyle.style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: defaultStyle.textHeightBehavior,
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: math.max(0.0, maxWidth));

    return painter.height;
  }
}

class _Card extends StatelessWidget {
  final InvestmentSummaryCardData data;

  const _Card({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(data.icon, size: 18, color: data.color),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Text(
                    data.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.sm),
            Text(
              data.value,
              style: theme.textTheme.displaySmall?.copyWith(color: data.color),
            ),
            if (data.caption != null) ...[
              SizedBox(height: spacing.xs),
              Text(
                data.caption!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
