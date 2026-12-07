import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/common/formatters/formatter.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:flutter/material.dart';

class InvestmentAssetCard extends StatelessWidget {
  final InvestmentAssetSummary summary;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  const InvestmentAssetCard({
    super.key,
    required this.summary,
    required this.onOpen,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final asset = summary.asset;

    return Card(
      key: Key('investment-card-${asset.id}'),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    asset.name,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: spacing.sm),
                _StatusBadge(isActive: asset.isActive),
              ],
            ),
            SizedBox(height: spacing.xs),
            Text(
              summary.category?.name ?? 'Sem categoria',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: spacing.md),
            Text(
              'Valor atual',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              summary.currentValue == null
                  ? '—'
                  : Formatter.value(summary.currentValue!),
              style: theme.textTheme.displayMedium,
            ),
            SizedBox(height: spacing.md),
            _InfoLine(
              label: 'Vencimento',
              value: asset.maturity == null
                  ? 'Indeterminado'
                  : Formatter.date(asset.maturity!),
            ),
            SizedBox(height: spacing.sm),
            _InfoLine(
              label: 'Última entrada',
              value: summary.lastEntry == null
                  ? 'Sem entradas registradas'
                  : Formatter.date(summary.lastEntry!.recordedAt),
            ),
            SizedBox(height: spacing.md),
            Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
            SizedBox(height: spacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                const minMetricColumnWidth = 120.0;
                final useTwoColumns = constraints.maxWidth >=
                    minMetricColumnWidth * 2 + spacing.md;
                final metricWidth = useTwoColumns
                    ? (constraints.maxWidth - spacing.md) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: useTwoColumns ? spacing.md : 0,
                  runSpacing: spacing.sm,
                  children: [
                    SizedBox(
                      width: metricWidth,
                      child: _Earnings(
                        label: 'Mês anterior',
                        value: summary.last1MonthEarnings,
                        colors: colors,
                      ),
                    ),
                    SizedBox(
                      width: metricWidth,
                      child: _Earnings(
                        label: 'Rendimento 3M',
                        value: summary.last3MonthsEarnings,
                        colors: colors,
                      ),
                    ),
                    SizedBox(
                      width: metricWidth,
                      child: _Earnings(
                        label: 'Rendimento 12M',
                        value: summary.last12MonthsEarnings,
                        colors: colors,
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: spacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: Key('investment-edit-${asset.id}'),
                  tooltip: 'Editar investimento',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
                TextButton.icon(
                  key: Key('investment-open-entries-${asset.id}'),
                  onPressed: onOpen,
                  style: TextButton.styleFrom(
                    minimumSize: Size(0, spacing.xl),
                    padding: EdgeInsets.symmetric(horizontal: spacing.xs),
                    textStyle: theme.textTheme.labelMedium,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.history),
                  label: const Text('Ver entradas'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;

  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive ? colors.positiveYieldBg : colors.neutralYieldBg,
        borderRadius: context.appSpacing.borderRadiusPill,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.appSpacing.sm,
          vertical: 2,
        ),
        child: Text(
          isActive ? 'Ativo' : 'Descontinuado',
          style: theme.textTheme.labelMedium?.copyWith(
            color: isActive ? colors.positiveYield : colors.neutralYield,
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(value, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _Earnings extends StatelessWidget {
  final String label;
  final double? value;
  final AppColors colors;

  const _Earnings({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = value == null
        ? theme.colorScheme.onSurfaceVariant
        : value! < 0
            ? colors.negativeYield
            : colors.positiveYield;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: context.appSpacing.xs),
        Text(
          value == null ? '—' : Formatter.signedValue(value!),
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
