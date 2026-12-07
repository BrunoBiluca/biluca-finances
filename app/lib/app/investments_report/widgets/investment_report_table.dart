import 'package:biluca_financas/app/themes/app_spacing.dart';
import 'package:flutter/material.dart';

class InvestmentReportCellData {
  final String text;
  final Color? color;
  final bool bold;

  const InvestmentReportCellData(this.text, {this.color, this.bold = false});
}

class InvestmentReportTable extends StatelessWidget {
  final List<String> headers;
  final List<List<InvestmentReportCellData>> rows;
  final Key? tableKey;

  const InvestmentReportTable({
    super.key,
    required this.headers,
    required this.rows,
    this.tableKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.appSpacing;
    final minWidth = 160.0 + headers.length * 120;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: minWidth,
        child: Column(
          key: tableKey,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.sm,
                vertical: spacing.sm,
              ),
              child: Row(
                children: [
                  for (final header in headers)
                    Expanded(
                      child: Text(
                        header,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            for (final row in rows)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: spacing.sm,
                ),
                child: Row(
                  children: [
                    for (final cell in row)
                      Expanded(
                        child: Text(
                          cell.text,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cell.color,
                            fontWeight: cell.bold ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
