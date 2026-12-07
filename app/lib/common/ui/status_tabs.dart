import 'package:flutter/material.dart';

class StatusTabOption<T> {
  final Key? key;
  final T value;
  final String label;
  final int count;

  const StatusTabOption({
    this.key,
    required this.value,
    required this.label,
    required this.count,
  });
}

class StatusTabs<T> extends StatelessWidget {
  final List<StatusTabOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final Widget? trailing;

  const StatusTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final option in options)
          _StatusTab<T>(
            option: option,
            selected: option.value == selected,
            onTap: () => onChanged(option.value),
          ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (trailing == null) return tabs;

          if (constraints.maxWidth < 980) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tabs,
                const SizedBox(height: 8),
                trailing!,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: tabs),
              const SizedBox(width: 16),
              trailing!,
            ],
          );
        },
      ),
    );
  }
}

class _StatusTab<T> extends StatelessWidget {
  final StatusTabOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  const _StatusTab({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: option.key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.surfaceContainerHigh
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${option.label} (${option.count})',
          style: theme.textTheme.labelMedium?.copyWith(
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
