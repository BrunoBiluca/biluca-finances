import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:biluca_financas/common/ui/forms/real_input_formatter.dart';
import 'package:flutter/material.dart';

class InvestmentCurrencyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool enabled;
  final Key? fieldKey;
  final ValueChanged<String>? onChanged;

  const InvestmentCurrencyField({
    super.key,
    required this.controller,
    required this.label,
    this.enabled = true,
    this.fieldKey,
    this.onChanged,
  });

  /// Returns the amount typed in the field converted to reais, or null when
  /// the field is empty or holds an invalid amount.
  static double? amountOf(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return null;
    try {
      return RealInputFormatter().parse(text);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      inputFormatters: [RealInputFormatter()],
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.appSpacing.md,
          vertical: context.appSpacing.md,
        ),
      ),
    );
  }
}
