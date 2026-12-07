import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/common/formatters/formatter.dart';
import 'package:biluca_financas/common/ui/forms/primary_text_field.dart';
import 'package:collection/collection.dart';
import 'package:biluca_financas/core/investments/models/investment_asset.dart';
import 'package:biluca_financas/core/investments/models/investment_category.dart';
import 'package:flutter/material.dart';

typedef InvestmentAssetSaveCallback = void Function({
  required String name,
  required String categoryName,
  required DateTime? maturity,
  required bool isActive,
  required bool hasIncome,
});

class InvestmentAssetFormModal extends StatefulWidget {
  final List<InvestmentCategory> categories;
  final InvestmentAsset? asset;
  final InvestmentAssetSaveCallback onSave;

  const InvestmentAssetFormModal({
    super.key,
    required this.categories,
    required this.onSave,
    this.asset,
  });

  @override
  State<InvestmentAssetFormModal> createState() =>
      _InvestmentAssetFormModalState();
}

class _InvestmentAssetFormModalState extends State<InvestmentAssetFormModal> {
  late final TextEditingController _name;
  late final TextEditingController _category;
  late DateTime? _maturity;
  late bool _isActive;
  late bool _hasIncome;

  String? _nameError;
  String? _categoryError;

  bool get _isEditing => widget.asset != null;

  @override
  void initState() {
    super.initState();
    final asset = widget.asset;
    _name = TextEditingController(text: asset?.name ?? '');
    _category = TextEditingController(
      text: widget.categories
          .where((category) => category.id == asset?.categoryId)
          .map((category) => category.name)
          .firstOrNull,
    );
    _maturity = asset?.maturity;
    _isActive = asset?.isActive ?? true;
    _hasIncome = asset?.hasIncome ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return AlertDialog(
      title: Text(
        _isEditing ? 'Editar investimento' : 'Novo investimento',
        style: theme.textTheme.displaySmall,
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryTextField(
                key: const Key('asset-form-name'),
                labelText: 'Nome do investimento',
                controller: _name,
                autofocus: true,
                externalErrorText: _nameError,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              SizedBox(height: spacing.lg),
              _categoryField(context),
              SizedBox(height: spacing.lg),
              _maturityField(context),
              SizedBox(height: spacing.md),
              _switchRow(
                context,
                key: const Key('asset-form-active'),
                label: 'Investimento ativo',
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              _switchRow(
                context,
                key: const Key('asset-form-income'),
                label: 'Possui proventos',
                value: _hasIncome,
                onChanged: (value) => setState(() => _hasIncome = value),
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
          key: const Key('asset-form-save'),
          onPressed: _save,
          child: Text(_isEditing ? 'Salvar' : 'Criar investimento'),
        ),
      ],
    );
  }

  Widget _categoryField(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: PrimaryTextField(
                key: const Key('asset-form-category'),
                labelText: 'Categoria',
                controller: _category,
                externalErrorText: _categoryError,
                onChanged: (_) {
                  if (_categoryError != null) {
                    setState(() => _categoryError = null);
                  }
                },
              ),
            ),
            if (widget.categories.isNotEmpty)
              PopupMenuButton<String>(
                key: const Key('asset-form-category-suggestions'),
                tooltip: 'Categorias existentes',
                icon: const Icon(Icons.arrow_drop_down),
                onSelected: (name) => setState(() => _category.text = name),
                itemBuilder: (context) => widget.categories
                    .map(
                      (category) => PopupMenuItem(
                        value: category.name,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
        SizedBox(height: context.appSpacing.xs),
        Text(
          'Escolha uma categoria existente ou digite uma nova.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _maturityField(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('asset-form-maturity'),
            onPressed: _pickMaturity,
            icon: const Icon(Icons.event),
            label: Text(
              _maturity == null
                  ? 'Definir vencimento'
                  : 'Vencimento: ${Formatter.date(_maturity!)}',
            ),
          ),
        ),
        if (_maturity != null)
          IconButton(
            key: const Key('asset-form-clear-maturity'),
            tooltip: 'Remover vencimento',
            onPressed: () => setState(() => _maturity = null),
            icon: Icon(
              Icons.close,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        SizedBox(width: spacing.xs),
      ],
    );
  }

  Widget _switchRow(
    BuildContext context, {
    required Key key,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      value: value,
      onChanged: onChanged,
    );
  }

  Future<void> _pickMaturity() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _maturity ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _maturity = selected);
  }

  void _save() {
    final name = _name.text.trim();
    final categoryName = _category.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Informe o nome do investimento' : null;
      _categoryError = categoryName.isEmpty ? 'Informe a categoria' : null;
    });
    if (name.isEmpty || categoryName.isEmpty) return;

    Navigator.of(context).pop();
    widget.onSave(
      name: name,
      categoryName: categoryName,
      maturity: _maturity,
      isActive: _isActive,
      hasIncome: _hasIncome,
    );
  }
}
