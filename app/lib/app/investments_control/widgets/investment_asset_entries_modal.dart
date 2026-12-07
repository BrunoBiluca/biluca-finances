import 'package:biluca_financas/app/investments_control/widgets/investment_currency_field.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/common/formatters/formatter.dart';
import 'package:biluca_financas/common/ui/forms/data_picker_field.dart';
import 'package:biluca_financas/core/investments/models/investment_asset_summary.dart';
import 'package:biluca_financas/core/investments/models/investment_entry.dart';
import 'package:flutter/material.dart';

typedef InvestmentEntrySaveCallback = void Function(
  InvestmentEntry entry,
);

class InvestmentAssetEntriesModal extends StatefulWidget {
  final InvestmentAssetSummary summary;
  final List<InvestmentEntry> entries;
  final InvestmentEntrySaveCallback onAdd;
  final InvestmentEntrySaveCallback onUpdate;
  final ValueChanged<String> onDelete;

  const InvestmentAssetEntriesModal({
    super.key,
    required this.summary,
    required this.entries,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<InvestmentAssetEntriesModal> createState() =>
      _InvestmentAssetEntriesModalState();
}

class _InvestmentAssetEntriesModalState
    extends State<InvestmentAssetEntriesModal> {
  final _value = TextEditingController();
  final _added = TextEditingController();
  final _removed = TextEditingController();
  final _income = TextEditingController();
  DateTime _recordedAt = DateTime.now();
  bool _showForm = false;
  String? _valueError;
  InvestmentEntry? _editingEntry;

  @override
  void dispose() {
    _value.dispose();
    _added.dispose();
    _removed.dispose();
    _income.dispose();
    super.dispose();
  }

  List<InvestmentEntry> get _sortedEntries => widget.entries.toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final asset = widget.summary.asset;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(asset.name, style: theme.textTheme.displaySmall),
          SizedBox(height: spacing.xs),
          Text(
            [
              widget.summary.category?.name ?? 'Sem categoria',
              asset.maturity == null
                  ? 'Vencimento: Indeterminado'
                  : 'Vencimento: ${Formatter.date(asset.maturity!)}',
              asset.isActive ? 'Ativo' : 'Descontinuado',
            ].join(' • '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_showForm) ...[
                _entryForm(context),
                SizedBox(height: spacing.lg),
              ],
              if (_sortedEntries.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing.lg),
                  child: Text(
                    'Nenhuma entrada registrada para este investimento.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final entry in _sortedEntries) _entryRow(context, entry),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
        if (asset.isActive && !_showForm)
          FilledButton.icon(
            key: const Key('add-entry-button'),
            onPressed: () => setState(() => _showForm = true),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar entrada'),
          ),
      ],
    );
  }

  Widget _entryForm(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final asset = widget.summary.asset;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: spacing.borderRadiusLg,
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _editingEntry == null ? 'Nova entrada' : 'Editar entrada',
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: spacing.md),
            Wrap(
              spacing: spacing.md,
              runSpacing: spacing.md,
              children: [
                SizedBox(
                  width: 160,
                  child: InvestmentCurrencyField(
                    controller: _value,
                    label: 'Valor atual',
                    fieldKey: const Key('entry-value'),
                    onChanged: (_) {
                      if (_valueError != null) {
                        setState(() => _valueError = null);
                      }
                    },
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: InvestmentCurrencyField(
                    controller: _added,
                    label: 'Adicionado',
                    fieldKey: const Key('entry-added'),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: InvestmentCurrencyField(
                    controller: _removed,
                    label: 'Removido',
                    fieldKey: const Key('entry-removed'),
                  ),
                ),
                if (asset.hasIncome)
                  SizedBox(
                    width: 160,
                    child: InvestmentCurrencyField(
                      controller: _income,
                      label: 'Provento',
                      fieldKey: const Key('entry-income'),
                    ),
                  ),
              ],
            ),
            SizedBox(height: spacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: DatePickerField(
                current: _recordedAt,
                onSelected: (date) {
                  if (date != null) setState(() => _recordedAt = date);
                },
              ),
            ),
            if (_valueError != null) ...[
              SizedBox(height: spacing.sm),
              Text(
                _valueError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            SizedBox(height: spacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _cancelForm,
                  child: const Text('Cancelar'),
                ),
                SizedBox(width: spacing.sm),
                FilledButton(
                  key: const Key('entry-save'),
                  onPressed: _save,
                  child: Text(
                    _editingEntry == null
                        ? 'Salvar entrada'
                        : 'Salvar alterações',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _entryRow(BuildContext context, InvestmentEntry entry) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final details = <String>[
      if (entry.added != 0) 'Adicionado ${Formatter.value(entry.added)}',
      if (entry.removed != 0) 'Removido ${Formatter.value(entry.removed)}',
      if (entry.income != 0) 'Provento ${Formatter.value(entry.income)}',
    ];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              Formatter.date(entry.recordedAt),
              style: theme.textTheme.labelSmall,
            ),
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatter.value(entry.value),
                  style: theme.textTheme.bodyMedium,
                ),
                if (details.isNotEmpty)
                  Text(
                    details.join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: Key('entry-edit-${entry.id}'),
            tooltip: 'Editar entrada',
            onPressed: () => _editEntry(entry),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            key: Key('entry-delete-${entry.id}'),
            tooltip: 'Remover entrada',
            onPressed: () => _confirmDelete(entry),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  void _editEntry(InvestmentEntry entry) {
    setState(() {
      _editingEntry = entry;
      _value.text = _currencyFieldText(entry.value);
      _added.text = _currencyFieldText(entry.added);
      _removed.text = _currencyFieldText(entry.removed);
      _income.text = _currencyFieldText(entry.income);
      _recordedAt = entry.recordedAt;
      _valueError = null;
      _showForm = true;
    });
  }

  void _cancelForm() {
    setState(() {
      _editingEntry = null;
      _value.clear();
      _added.clear();
      _removed.clear();
      _income.clear();
      _valueError = null;
      _showForm = false;
    });
  }

  String _currencyFieldText(double value) =>
      Formatter.value(value).replaceAll('\u00A0', ' ');

  Future<void> _confirmDelete(InvestmentEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover entrada'),
        content: const Text(
          'Tem certeza de que deseja remover esta entrada? '
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            key: const Key('entry-delete-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('entry-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmed == true) widget.onDelete(entry.id);
  }

  void _save() {
    final value = InvestmentCurrencyField.amountOf(_value);
    if (value == null) {
      setState(() => _valueError = 'Informe o valor da entrada');
      return;
    }

    final editingEntry = _editingEntry;
    final added = InvestmentCurrencyField.amountOf(_added) ?? 0;
    final removed = InvestmentCurrencyField.amountOf(_removed) ?? 0;
    final income = widget.summary.asset.hasIncome
        ? InvestmentCurrencyField.amountOf(_income) ?? 0
        : 0.0;
    final entry = editingEntry == null
        ? InvestmentEntry.create(
            assetId: widget.summary.asset.id,
            value: value,
            added: added,
            removed: removed,
            income: income,
            recordedAt: _recordedAt,
          )
        : InvestmentEntry(
            id: editingEntry.id,
            assetId: editingEntry.assetId,
            value: value,
            added: added,
            removed: removed,
            income: income,
            recordedAt: _recordedAt,
          );
    if (editingEntry == null) {
      widget.onAdd(entry);
    } else {
      widget.onUpdate(entry);
    }

    setState(() {
      _value.clear();
      _added.clear();
      _removed.clear();
      _income.clear();
      _editingEntry = null;
      _showForm = false;
    });
  }
}
