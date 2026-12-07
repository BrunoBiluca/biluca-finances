import 'package:biluca_financas/app/investments_control/widgets/investment_currency_field.dart';
import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/common/ui/forms/data_picker_field.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_batch_entry.dart';
import 'package:biluca_financas/core/investments/services/investment_batch_rules.dart';
import 'package:flutter/material.dart';

typedef InvestmentBatchSaveCallback = void Function(
  List<InvestmentBatchEntry> entries,
  DateTime recordedAt,
);

class _AssetFields {
  final InvestmentAsset asset;
  final TextEditingController value = TextEditingController();
  final TextEditingController added = TextEditingController();
  final TextEditingController removed = TextEditingController();
  final TextEditingController income = TextEditingController();

  _AssetFields(this.asset);

  void dispose() {
    value.dispose();
    added.dispose();
    removed.dispose();
    income.dispose();
  }

  InvestmentBatchEntry toEntry() => InvestmentBatchEntry(
        asset: asset,
        value: InvestmentCurrencyField.amountOf(value),
        added: InvestmentCurrencyField.amountOf(added),
        removed: InvestmentCurrencyField.amountOf(removed),
        income: InvestmentCurrencyField.amountOf(income),
      );
}

class InvestmentBatchEntryModal extends StatefulWidget {
  final List<InvestmentAsset> assets;
  final InvestmentBatchSaveCallback onSave;
  final DateTime? today;

  const InvestmentBatchEntryModal({
    super.key,
    required this.assets,
    required this.onSave,
    this.today,
  });

  @override
  State<InvestmentBatchEntryModal> createState() =>
      _InvestmentBatchEntryModalState();
}

class _InvestmentBatchEntryModalState extends State<InvestmentBatchEntryModal> {
  static const _assetColumnWidth = 220.0;
  static const _entryColumnWidth = 170.0;
  static const _batchTableWidth = _assetColumnWidth + 4 * _entryColumnWidth;

  late final List<_AssetFields> _fields;
  late DateTime _recordedAt;

  @override
  void initState() {
    super.initState();
    _recordedAt = widget.today ?? DateTime.now();
    _fields = widget.assets.map(_AssetFields.new).toList();
  }

  @override
  void dispose() {
    for (final fields in _fields) {
      fields.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final batch = _fields.map((fields) => fields.toEntry()).toList();
    final canSave = InvestmentBatchRules.canSave(batch);

    return AlertDialog(
      title: Text('Criar novas entradas', style: theme.textTheme.displaySmall),
      content: SizedBox(
        width: _batchTableWidth,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Informe o valor atual de cada investimento ativo. Os valores '
                'adicionado e removido são opcionais e o provento só é aceito '
                'por investimentos que possuem proventos.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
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
              SizedBox(height: spacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= _batchTableWidth) {
                    return _batchTable(context);
                  }
                  return _compactBatch(context, constraints.maxWidth);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('batch-save'),
          onPressed: canSave ? _save : null,
          child: const Text('Salvar entradas'),
        ),
      ],
    );
  }

  Widget _compactBatch(BuildContext context, double width) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final useTwoColumns = width >= 480;
    final fieldWidth =
        (width - 2 * spacing.md - (useTwoColumns ? spacing.md : 0)) /
            (useTwoColumns ? 2 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final fields in _fields) ...[
          Container(
            padding: EdgeInsets.all(spacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: spacing.borderRadiusMd,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fields.asset.name,
                  style: theme.textTheme.bodyMedium,
                ),
                if (!fields.asset.hasIncome)
                  Text(
                    'Sem proventos',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                SizedBox(height: spacing.sm),
                Wrap(
                  spacing: useTwoColumns ? spacing.md : 0,
                  runSpacing: spacing.sm,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: _currencyField(
                        fields,
                        fields.added,
                        'Adicionado',
                        'added',
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _currencyField(
                        fields,
                        fields.removed,
                        'Removido',
                        'removed',
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _currencyField(
                        fields,
                        fields.value,
                        'Valor atual',
                        'value',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: _currencyField(
                        fields,
                        fields.income,
                        'Provento',
                        'income',
                        enabled: fields.asset.hasIncome,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: spacing.sm),
        ],
      ],
    );
  }

  Widget _batchTable(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget header(
      String text, {
      double width = _entryColumnWidth,
    }) =>
        SizedBox(
          width: width,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child: Text(text, style: headerStyle),
          ),
        );

    return SizedBox(
      width: _batchTableWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              header('Investimento', width: _assetColumnWidth),
              header('Valor adicionado'),
              header('Valor removido'),
              header('Valor atual'),
              header('Provento'),
            ],
          ),
          SizedBox(height: spacing.sm),
          for (final fields in _fields) ...[
            _row(context, fields),
            SizedBox(height: spacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, _AssetFields fields) {
    final spacing = context.appSpacing;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: _assetColumnWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fields.asset.name,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (!fields.asset.hasIncome)
                  Text(
                    'Sem proventos',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: _entryColumnWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child: _currencyField(fields, fields.added, 'Adicionado', 'added'),
          ),
        ),
        SizedBox(
          width: _entryColumnWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child:
                _currencyField(fields, fields.removed, 'Removido', 'removed'),
          ),
        ),
        SizedBox(
          width: _entryColumnWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child: _currencyField(
              fields,
              fields.value,
              'Valor atual',
              'value',
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
        SizedBox(
          width: _entryColumnWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
            child: _currencyField(
              fields,
              fields.income,
              'Provento',
              'income',
              enabled: fields.asset.hasIncome,
            ),
          ),
        ),
      ],
    );
  }

  Widget _currencyField(
    _AssetFields fields,
    TextEditingController controller,
    String label,
    String field, {
    bool enabled = true,
    ValueChanged<String>? onChanged,
  }) =>
      InvestmentCurrencyField(
        controller: controller,
        label: label,
        enabled: enabled,
        fieldKey: Key('batch-$field-${fields.asset.id}'),
        onChanged: onChanged,
      );

  void _save() {
    final batch = _fields.map((fields) => fields.toEntry()).toList();
    if (!InvestmentBatchRules.canSave(batch)) return;

    Navigator.of(context).pop();
    widget.onSave(batch, _recordedAt);
  }
}
