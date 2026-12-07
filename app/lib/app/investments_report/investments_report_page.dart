import 'package:biluca_financas/app/investments_report/widgets/investment_category_section.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_labels.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_month_category_section.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_monthly_chart.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_period_selector.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_report_cards.dart';
import 'package:biluca_financas/app/investments_report/widgets/investment_summary_cards.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_bloc.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_events.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class InvestmentsReportPage extends StatelessWidget {
  const InvestmentsReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = BlocProvider(
          create: (_) => GetIt.I<InvestmentsReportBloc>()
            ..add(const LoadInvestmentReport()),
          child: const _InvestmentsReportContent(),
        );

        return constraints.hasBoundedHeight
            ? SingleChildScrollView(child: content)
            : content;
      },
    );
  }
}

class _InvestmentsReportContent extends StatelessWidget {
  const _InvestmentsReportContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvestmentsReportBloc, InvestmentsReportState>(
      builder: (context, state) {
        final report = state.report;

        if (report == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, state),
              SizedBox(height: context.appSpacing.lg),
              if (state.failureMessage != null)
                _buildFailure(context, state.failureMessage!)
              else
                const Center(child: CircularProgressIndicator()),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, state),
            if (state.failureMessage != null) ...[
              SizedBox(height: context.appSpacing.md),
              _buildFailure(context, state.failureMessage!),
            ],
            if (state.isLoading) ...[
              SizedBox(height: context.appSpacing.md),
              const LinearProgressIndicator(minHeight: 2),
            ],
            SizedBox(height: context.appSpacing.lg),
            InvestmentMonthlyChart(
              months: report.months,
              selectedMonth: state.selectedMonth,
              onSelectMonth: (month) => context
                  .read<InvestmentsReportBloc>()
                  .add(SelectInvestmentMonth(month)),
            ),
            SizedBox(height: context.appSpacing.lg),
            if (state.isMonthView)
              _buildMonthView(context, state)
            else
              _buildPeriodView(context, state),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, InvestmentsReportState state) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Investimentos',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: spacing.xs),
        Text(
          'Relatório de Investimentos',
          key: const Key('investments-report-title'),
          style: theme.textTheme.displaySmall,
        ),
        SizedBox(height: spacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(
            'Acompanhe a evolução patrimonial, a rentabilidade, os proventos e '
            'a alocação por categoria de cada investimento.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(height: spacing.lg),
        InvestmentPeriodSelector(
          period: state.period,
          years: state.years,
          selectedMonth: state.selectedMonth,
          onPeriodChanged: (period) => context
              .read<InvestmentsReportBloc>()
              .add(ChangeInvestmentPeriod(period)),
          onClearMonth: () => context
              .read<InvestmentsReportBloc>()
              .add(const ClearInvestmentMonth()),
        ),
        SizedBox(height: spacing.md),
      ],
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
                key: const Key('investments-report-failure'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context
                  .read<InvestmentsReportBloc>()
                  .add(const LoadInvestmentReport()),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodView(
    BuildContext context,
    InvestmentsReportState state,
  ) {
    final report = state.report!;
    final spacing = context.appSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InvestmentSummaryCards(
          cards: investmentPeriodCards(context, report.summary),
        ),
        SizedBox(height: spacing.lg),
        if (report.categories.isEmpty)
          _buildEmptyState(
              context, 'Nenhum investimento registrado no período.')
        else
          for (final category in report.categories) ...[
            InvestmentCategorySection(
              report: category,
              months: report.months.map((month) => month.month).toList(),
            ),
            SizedBox(height: spacing.lg),
          ],
      ],
    );
  }

  Widget _buildMonthView(
    BuildContext context,
    InvestmentsReportState state,
  ) {
    final monthReport = state.monthReport!;
    final spacing = context.appSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          investmentMonthLabel(state.selectedMonth!),
          key: const Key('investments-report-month-title'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SizedBox(height: spacing.md),
        InvestmentSummaryCards(
          cards: investmentMonthCards(context, monthReport),
        ),
        SizedBox(height: spacing.lg),
        if (monthReport.categories.isEmpty)
          _buildEmptyState(
            context,
            'Nenhum investimento registrado neste mês.',
          )
        else
          for (final category in monthReport.categories) ...[
            InvestmentMonthCategorySection(
              report: category,
              month: state.selectedMonth!,
            ),
            SizedBox(height: spacing.lg),
          ],
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return Container(
      key: const Key('investments-report-empty'),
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
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
