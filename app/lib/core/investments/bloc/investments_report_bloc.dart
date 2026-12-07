import 'package:biluca_financas/core/investments/bloc/investments_report_events.dart';
import 'package:biluca_financas/core/investments/bloc/investments_report_states.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/models/investment_period.dart';
import 'package:biluca_financas/core/investments/models/investment_report.dart';
import 'package:biluca_financas/core/investments/services/investment_report_service.dart';
import 'package:biluca_financas/core/investments/services/investments_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

class InvestmentsReportBloc
    extends Bloc<InvestmentsReportEvent, InvestmentsReportState> {
  final InvestmentsRepo repo;
  final InvestmentReportService reportService;
  final Logger? log;
  final DateTime Function() now;

  List<InvestmentAsset> _assets = const [];
  List<InvestmentCategory> _categories = const [];
  bool _loaded = false;

  InvestmentsReportBloc({
    required this.repo,
    this.reportService = const InvestmentReportService(),
    this.log,
    DateTime Function()? now,
  })  : now = now ?? DateTime.now,
        super(const InvestmentsReportInitial()) {
    on<LoadInvestmentReport>(_onLoad);
    on<ChangeInvestmentPeriod>(_onChangePeriod);
    on<SelectInvestmentMonth>(_onSelectMonth);
    on<ClearInvestmentMonth>(_onClearMonth);
  }

  Future<void> _onLoad(
    LoadInvestmentReport event,
    Emitter<InvestmentsReportState> emit,
  ) async {
    emit(_state(isLoading: true, clearFailure: true));
    try {
      _assets = await repo.getAssets();
      _categories = await repo.getCategories();
      final entries = await repo.getEntries();
      _loaded = true;

      emit(
        _state(
          years: reportService.availableYears(entries: entries, now: now()),
          report: _buildReport(entries, state.period),
          isLoading: false,
          clearFailure: true,
        ),
      );
    } catch (error, stackTrace) {
      log?.severe('Failed to load the investment report', error, stackTrace);
      emit(
        _state(
          isLoading: false,
          failureMessage:
              'Não foi possível carregar o relatório. Tente novamente.',
        ),
      );
    }
  }

  Future<void> _onChangePeriod(
    ChangeInvestmentPeriod event,
    Emitter<InvestmentsReportState> emit,
  ) async {
    await _ensureLoaded(emit);
    if (!_loaded) return;

    final entries = await repo.getEntries();
    emit(
      _state(
        period: event.period,
        report: _buildReport(entries, event.period),
        selectedMonth: null,
        clearMonth: true,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onSelectMonth(
    SelectInvestmentMonth event,
    Emitter<InvestmentsReportState> emit,
  ) async {
    await _ensureLoaded(emit);
    if (!_loaded) return;

    try {
      final entries = await repo.getEntries();
      emit(
        _state(
          selectedMonth: DateTime(event.month.year, event.month.month),
          monthReport: reportService.buildMonthReport(
            assets: _assets,
            categories: _categories,
            entries: entries,
            month: event.month,
          ),
          clearFailure: true,
        ),
      );
    } catch (error, stackTrace) {
      log?.severe('Failed to load the investment month', error, stackTrace);
      emit(
        _state(
          failureMessage:
              'Não foi possível carregar o mês selecionado. Tente novamente.',
        ),
      );
    }
  }

  void _onClearMonth(
    ClearInvestmentMonth event,
    Emitter<InvestmentsReportState> emit,
  ) {
    emit(_state(clearMonth: true));
  }

  Future<void> _ensureLoaded(
    Emitter<InvestmentsReportState> emit,
  ) async {
    if (_loaded) return;

    emit(_state(isLoading: true, clearFailure: true));
    try {
      _assets = await repo.getAssets();
      _categories = await repo.getCategories();
      _loaded = true;
    } catch (error, stackTrace) {
      log?.severe('Failed to load investment data', error, stackTrace);
      emit(
        _state(
          isLoading: false,
          failureMessage:
              'Não foi possível carregar o relatório. Tente novamente.',
        ),
      );
    }
  }

  InvestmentReport _buildReport(
    List<InvestmentEntry> entries,
    InvestmentPeriod period,
  ) {
    return reportService.buildReport(
      assets: _assets,
      categories: _categories,
      entries: entries,
      period: period,
      now: now(),
    );
  }

  InvestmentsReportChanged _state({
    InvestmentPeriod? period,
    List<int>? years,
    InvestmentReport? report,
    InvestmentMonthReport? monthReport,
    DateTime? selectedMonth,
    bool? isLoading,
    String? failureMessage,
    bool clearFailure = false,
    bool clearMonth = false,
  }) {
    return InvestmentsReportChanged(
      period: period ?? state.period,
      years: years ?? state.years,
      report: report ?? state.report,
      monthReport: clearMonth ? null : (monthReport ?? state.monthReport),
      selectedMonth:
          clearMonth ? null : (selectedMonth ?? state.selectedMonth),
      isLoading: isLoading ?? false,
      failureMessage:
          clearFailure ? null : (failureMessage ?? state.failureMessage),
    );
  }
}
