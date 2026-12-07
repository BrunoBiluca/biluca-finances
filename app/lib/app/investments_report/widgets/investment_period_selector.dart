import 'package:biluca_financas/app/investments_report/widgets/investment_labels.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:flutter/material.dart';

class InvestmentPeriodSelector extends StatelessWidget {
  final InvestmentPeriod period;
  final List<int> years;
  final DateTime? selectedMonth;
  final ValueChanged<InvestmentPeriod> onPeriodChanged;
  final VoidCallback onClearMonth;

  const InvestmentPeriodSelector({
    super.key,
    required this.period,
    required this.years,
    required this.selectedMonth,
    required this.onPeriodChanged,
    required this.onClearMonth,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;
    final options = <InvestmentPeriod>[
      const InvestmentPeriod.last12Months(),
      for (final year in years) InvestmentPeriod.forYear(year),
      const InvestmentPeriod.last5Years(),
      const InvestmentPeriod.allTime(),
    ];

    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (selectedMonth != null) _selectedMonthPill(context, selectedMonth!),
        for (final option in options)
          ChoiceChip(
            key: Key('period-${option.label}'),
            label: Text(option.label),
            selected: option == period && selectedMonth == null,
            onSelected: (_) => onPeriodChanged(option),
          ),
      ],
    );
  }

  Widget _selectedMonthPill(BuildContext context, DateTime month) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final chipTheme = ChipTheme.of(context);
    final labelStyle = chipTheme.secondaryLabelStyle ??
        chipTheme.labelStyle ??
        theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        );
    final pillColor =
        chipTheme.selectedColor ?? theme.colorScheme.secondaryContainer;
    final closeColor =
        labelStyle?.color ?? theme.colorScheme.onSecondaryContainer;

    return Material(
      key: const Key('selected-month-pill'),
      color: pillColor,
      shape: chipTheme.shape ?? const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: chipTheme.padding ??
            EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(investmentMonthLabel(month), style: labelStyle),
            SizedBox(width: spacing.xs),
            IconButton(
              key: const Key('selected-month-clear'),
              onPressed: onClearMonth,
              tooltip: null,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              iconSize: 18,
              color: closeColor,
              icon: const Icon(
                Icons.close,
                semanticLabel: 'Fechar mês específico',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
