import 'package:biluca_financas/core/investments/bloc/investments_control_events.dart';
import 'package:biluca_financas/core/investments/bloc/investments_control_states.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:biluca_financas/core/investments/services/investment_batch_rules.dart';
import 'package:biluca_financas/core/investments/services/investment_report_service.dart';
import 'package:biluca_financas/core/investments/services/investments_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

class InvestmentsControlBloc
    extends Bloc<InvestmentsControlEvent, InvestmentsControlState> {
  final InvestmentsRepo repo;
  final InvestmentReportService reportService;
  final Logger? log;
  final DateTime Function() now;

  InvestmentsControlBloc({
    required this.repo,
    this.reportService = const InvestmentReportService(),
    this.log,
    DateTime Function()? now,
  })  : now = now ?? DateTime.now,
        super(const InvestmentsControlInitial()) {
    on<LoadInvestments>(_onLoad);
    on<ChangeInvestmentsTab>(_onChangeTab);
    on<CreateInvestmentAsset>(_onCreateAsset);
    on<UpdateInvestmentAsset>(_onUpdateAsset);
    on<SaveBatchEntries>(_onSaveBatch);
    on<AddInvestmentEntry>(_onAddEntry);
    on<UpdateInvestmentEntry>(_onUpdateEntry);
    on<DeleteInvestmentEntry>(_onDeleteEntry);
  }

  Future<void> _onLoad(
    LoadInvestments event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _reload(emit, isLoading: true);
  }

  void _onChangeTab(
    ChangeInvestmentsTab event,
    Emitter<InvestmentsControlState> emit,
  ) {
    emit(_state(tab: event.tab));
  }

  Future<void> _onCreateAsset(
    CreateInvestmentAsset event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(emit, () async {
      final category = await repo.saveCategory(event.categoryName);
      final asset = InvestmentAsset.create(
        name: event.name,
        categoryId: category.id,
        maturity: event.maturity,
        isActive: event.isActive,
        hasIncome: event.hasIncome,
        createdAt: now(),
      );
      await repo.addAsset(asset);
    });
  }

  Future<void> _onUpdateAsset(
    UpdateInvestmentAsset event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(emit, () async {
      final current = _assetById(event.assetId);
      if (current == null) return;

      final category = await repo.saveCategory(event.categoryName);
      await repo.updateAsset(
        current.copyWith(
          name: event.name,
          categoryId: category.id,
          maturity: event.maturity,
          clearMaturity: event.maturity == null,
          isActive: event.isActive,
          hasIncome: event.hasIncome,
        ),
      );
    });
  }

  Future<void> _onSaveBatch(
    SaveBatchEntries event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(
      emit,
      () async {
        final entries = InvestmentBatchRules.buildEntries(
          event.entries,
          recordedAt: event.recordedAt,
        );
        await repo.addAllEntries(entries);
      },
      validate: () => InvestmentBatchRules.canSave(event.entries),
      validationMessage:
          'Informe o valor atual de todos os investimentos para salvar.',
    );
  }

  Future<void> _onAddEntry(
    AddInvestmentEntry event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(emit, () => repo.addEntry(event.entry));
  }

  Future<void> _onUpdateEntry(
    UpdateInvestmentEntry event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(emit, () => repo.updateEntry(event.entry));
  }

  Future<void> _onDeleteEntry(
    DeleteInvestmentEntry event,
    Emitter<InvestmentsControlState> emit,
  ) async {
    await _save(emit, () => repo.deleteEntry(event.entryId));
  }

  Future<void> _save(
    Emitter<InvestmentsControlState> emit,
    Future<void> Function() action, {
    bool Function()? validate,
    String? validationMessage,
  }) async {
    if (validate != null && !validate()) {
      emit(_state(failureMessage: validationMessage));
      return;
    }

    emit(_state(isSaving: true, clearFailure: true));
    try {
      await action();
      await _reload(emit);
    } catch (error, stackTrace) {
      log?.severe('Failed to save investment data', error, stackTrace);
      emit(
        _state(
          failureMessage: 'Não foi possível salvar os investimentos. '
              'Tente novamente.',
        ),
      );
    }
  }

  Future<void> _reload(
    Emitter<InvestmentsControlState> emit, {
    bool isLoading = false,
  }) async {
    emit(_state(isLoading: isLoading, clearFailure: true));
    try {
      final categories = await repo.getCategories();
      final assets = await repo.getAssets();
      final entries = await repo.getEntries();
      final categoriesById = {for (final c in categories) c.id: c};
      final entriesByAsset = <String, List<InvestmentEntry>>{};
      for (final entry in entries) {
        entriesByAsset.putIfAbsent(entry.assetId, () => []).add(entry);
      }

      final summaries = assets
          .map(
            (asset) => reportService.summarizeAsset(
              asset: asset,
              category: categoriesById[asset.categoryId],
              entries: entriesByAsset[asset.id] ?? const [],
            ),
          )
          .toList()
        ..sort((a, b) => a.asset.name.compareTo(b.asset.name));

      emit(
        _state(
          summaries: summaries,
          categories: categories,
          entries: entries,
          isLoading: false,
          clearFailure: true,
        ),
      );
    } catch (error, stackTrace) {
      log?.severe('Failed to load investment data', error, stackTrace);
      emit(
        _state(
          isLoading: false,
          failureMessage:
              'Não foi possível carregar os investimentos. Tente novamente.',
        ),
      );
    }
  }

  InvestmentAsset? _assetById(String id) {
    for (final summary in state.summaries) {
      if (summary.asset.id == id) return summary.asset;
    }
    return null;
  }

  InvestmentsControlChanged _state({
    List<InvestmentAssetSummary>? summaries,
    List<InvestmentCategory>? categories,
    List<InvestmentEntry>? entries,
    InvestmentsTab? tab,
    bool? isLoading,
    bool? isSaving,
    String? failureMessage,
    bool clearFailure = false,
  }) {
    return InvestmentsControlChanged(
      summaries: summaries ?? state.summaries,
      categories: categories ?? state.categories,
      entries: entries ?? state.entries,
      tab: tab ?? state.tab,
      isLoading: isLoading ?? state.isLoading,
      isSaving: isSaving ?? false,
      failureMessage:
          clearFailure ? null : (failureMessage ?? state.failureMessage),
    );
  }
}
