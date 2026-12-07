import 'package:biluca_financas/core/accountability/models/accountability_identification_type.dart';
import 'package:biluca_financas/common/ui/status_tabs.dart';
import 'package:flutter/material.dart';

enum IdentificationStatusFilter { all, active, discontinued }

class IdentificationStatusTabs extends StatelessWidget {
  final IdentificationStatusFilter selected;
  final int total;
  final int active;
  final int discontinued;
  final ValueChanged<IdentificationStatusFilter> onChanged;
  final AccountabilityIdentificationType? typeFilter;
  final ValueChanged<AccountabilityIdentificationType?> onTypeChanged;

  const IdentificationStatusTabs({
    super.key,
    required this.selected,
    required this.total,
    required this.active,
    required this.discontinued,
    required this.onChanged,
    required this.typeFilter,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusTabs = StatusTabs<IdentificationStatusFilter>(
      options: [
        StatusTabOption(
          key: const Key('identification-tab-all'),
          value: IdentificationStatusFilter.all,
          label: 'Todas as categorias',
          count: total,
        ),
        StatusTabOption(
          key: const Key('identification-tab-active'),
          value: IdentificationStatusFilter.active,
          label: 'Categorias ativas',
          count: active,
        ),
        StatusTabOption(
          key: const Key('identification-tab-discontinued'),
          value: IdentificationStatusFilter.discontinued,
          label: 'Categorias descontinuadas',
          count: discontinued,
        ),
      ],
      selected: selected,
      onChanged: onChanged,
      trailing: IdentificationTypeFilter(
        selected: typeFilter,
        onChanged: onTypeChanged,
      ),
    );

    return statusTabs;
  }
}

class IdentificationTypeFilter extends StatelessWidget {
  final AccountabilityIdentificationType? selected;
  final ValueChanged<AccountabilityIdentificationType?> onChanged;

  const IdentificationTypeFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Tipo:', style: theme.textTheme.bodyMedium),
        _TypePill(
          key: const Key('identification-type-filter-all'),
          label: 'Todos',
          selected: selected == null,
          onTap: () => onChanged(null),
        ),
        _TypePill(
          key: const Key('identification-type-filter-income'),
          label: 'Receita',
          selected: selected == AccountabilityIdentificationType.income,
          onTap: () => onChanged(AccountabilityIdentificationType.income),
        ),
        _TypePill(
          key: const Key('identification-type-filter-expense'),
          label: 'Despesa',
          selected: selected == AccountabilityIdentificationType.expense,
          onTap: () => onChanged(AccountabilityIdentificationType.expense),
        ),
        _TypePill(
          key: const Key('identification-type-filter-investment'),
          label: 'Investimento',
          selected: selected == AccountabilityIdentificationType.investment,
          onTap: () => onChanged(AccountabilityIdentificationType.investment),
        ),
      ],
    );
  }
}

class _TypePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.surfaceContainerHigh
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
