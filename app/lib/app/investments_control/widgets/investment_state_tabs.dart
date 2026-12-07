import 'package:biluca_financas/core/investments/bloc/investments_control_events.dart';
import 'package:biluca_financas/common/ui/status_tabs.dart';
import 'package:flutter/material.dart';

class InvestmentStateTabs extends StatelessWidget {
  final InvestmentsTab selected;
  final int total;
  final int active;
  final int discontinued;
  final ValueChanged<InvestmentsTab> onChanged;

  const InvestmentStateTabs({
    super.key,
    required this.selected,
    required this.total,
    required this.active,
    required this.discontinued,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return StatusTabs<InvestmentsTab>(
      key: const Key('investment-state-tabs'),
      options: [
        StatusTabOption(
          key: const Key('investment-tab-all'),
          value: InvestmentsTab.all,
          label: 'Todos os investimentos',
          count: total,
        ),
        StatusTabOption(
          key: const Key('investment-tab-active'),
          value: InvestmentsTab.active,
          label: 'Investimentos ativos',
          count: active,
        ),
        StatusTabOption(
          key: const Key('investment-tab-discontinued'),
          value: InvestmentsTab.discontinued,
          label: 'Investimentos descontinuados',
          count: discontinued,
        ),
      ],
      selected: selected,
      onChanged: onChanged,
    );
  }
}
