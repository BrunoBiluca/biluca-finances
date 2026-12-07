import 'package:biluca_financas/app/investments_control/widgets/investment_asset_card.dart';
import 'package:biluca_financas/app/investments_control/widgets/investment_asset_entries_modal.dart';
import 'package:biluca_financas/app/investments_control/widgets/investment_asset_form_modal.dart';
import 'package:biluca_financas/app/investments_control/widgets/investment_batch_entry_modal.dart';
import 'package:biluca_financas/app/investments_control/widgets/investment_state_tabs.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_bloc.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_events.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_states.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class InvestmentsControlPage extends StatelessWidget {
  const InvestmentsControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<InvestmentsControlBloc>()..add(const LoadInvestments()),
      child: const _InvestmentsControlContent(),
    );
  }
}

class _InvestmentsControlContent extends StatelessWidget {
  const _InvestmentsControlContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvestmentsControlBloc, InvestmentsControlState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            if (state.failureMessage != null) ...[
              SizedBox(height: context.appSpacing.md),
              _buildFailure(context, state.failureMessage!),
            ],
            SizedBox(height: context.appSpacing.lg),
            InvestmentStateTabs(
              selected: state.tab,
              total: state.summaries.length,
              active: state.summaries.where((s) => s.asset.isActive).length,
              discontinued:
                  state.summaries.where((s) => s.asset.isDiscontinued).length,
              onChanged: (tab) => context
                  .read<InvestmentsControlBloc>()
                  .add(ChangeInvestmentsTab(tab)),
            ),
            if (state.isLoading) ...[
              SizedBox(height: context.appSpacing.md),
              const LinearProgressIndicator(minHeight: 2),
            ],
            SizedBox(height: context.appSpacing.lg),
            _buildList(context, state),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Investimentos',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: spacing.xs),
        Text(
          'Controle de Investimentos',
          key: const Key('investments-control-title'),
          style: theme.textTheme.displaySmall,
        ),
        SizedBox(height: spacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Gerencie seus ativos, registre valores e proventos manualmente e '
            'acompanhe a última entrada de cada investimento.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );

    final actions = Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        OutlinedButton.icon(
          key: const Key('batch-entry-button'),
          onPressed: () => _openBatch(context),
          icon: const Icon(Icons.playlist_add),
          label: const Text('Criar novas entradas'),
        ),
        FilledButton.icon(
          key: const Key('new-investment-button'),
          onPressed: () => _openAssetForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Novo investimento'),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 860) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              SizedBox(height: spacing.md),
              actions,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: title),
            SizedBox(width: spacing.lg),
            actions,
          ],
        );
      },
    );
  }

  Widget _buildFailure(BuildContext context, String message) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: spacing.borderRadiusMd,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                key: const Key('investments-control-failure'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.read<InvestmentsControlBloc>().add(
                    const LoadInvestments(),
                  ),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, InvestmentsControlState state) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final summaries = state.visibleSummaries;

    if (summaries.isEmpty) {
      return Container(
        key: const Key('investments-control-empty'),
        padding: EdgeInsets.symmetric(
          vertical: spacing.xl,
          horizontal: spacing.lg,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: spacing.borderRadiusLg,
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.savings_outlined,
              size: 32,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: spacing.sm),
            Text(
              'Nenhum investimento nesta visão ainda.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const minCardWidth = 340.0;
        final columns =
            (constraints.maxWidth / minCardWidth).floor().clamp(1, 4);
        final cardWidth =
            (constraints.maxWidth - spacing.md * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing.md,
          runSpacing: spacing.md,
          children: [
            for (final summary in summaries)
              SizedBox(
                width: cardWidth,
                child: InvestmentAssetCard(
                  summary: summary,
                  onOpen: () => _openEntries(context, summary),
                  onEdit: () => _openAssetForm(
                    context,
                    asset: summary.asset,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openAssetForm(BuildContext context, {InvestmentAsset? asset}) {
    final bloc = context.read<InvestmentsControlBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => InvestmentAssetFormModal(
        categories: bloc.state.categories,
        asset: asset,
        onSave: ({
          required name,
          required categoryName,
          required maturity,
          required isActive,
          required hasIncome,
        }) {
          if (asset == null) {
            bloc.add(
              CreateInvestmentAsset(
                name: name,
                categoryName: categoryName,
                maturity: maturity,
                isActive: isActive,
                hasIncome: hasIncome,
              ),
            );
            return;
          }

          bloc.add(
            UpdateInvestmentAsset(
              assetId: asset.id,
              name: name,
              categoryName: categoryName,
              maturity: maturity,
              isActive: isActive,
              hasIncome: hasIncome,
            ),
          );
        },
      ),
    );
  }

  void _openBatch(BuildContext context) {
    final bloc = context.read<InvestmentsControlBloc>();
    final assets = bloc.state.summaries
        .where((summary) => summary.asset.acceptsNewEntries)
        .map((summary) => summary.asset)
        .toList();

    if (assets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não há investimentos ativos para receber entradas.'),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (_) => InvestmentBatchEntryModal(
        assets: assets,
        onSave: (entries, recordedAt) => bloc.add(
          SaveBatchEntries(entries: entries, recordedAt: recordedAt),
        ),
      ),
    );
  }

  void _openEntries(BuildContext context, InvestmentAssetSummary summary) {
    final bloc = context.read<InvestmentsControlBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider<InvestmentsControlBloc>.value(
        value: bloc,
        child: BlocBuilder<InvestmentsControlBloc, InvestmentsControlState>(
          buildWhen: (previous, current) => previous.entries != current.entries,
          builder: (context, state) => InvestmentAssetEntriesModal(
            summary: summary,
            entries: state.entriesOf(summary.asset.id),
            onAdd: (entry) => bloc.add(AddInvestmentEntry(entry)),
            onUpdate: (entry) => bloc.add(UpdateInvestmentEntry(entry)),
            onDelete: (entryId) => bloc.add(DeleteInvestmentEntry(entryId)),
          ),
        ),
      ),
    );
  }
}
