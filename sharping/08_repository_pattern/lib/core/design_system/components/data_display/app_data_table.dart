import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AppDataColumn<T> {
  const AppDataColumn({
    required this.label,
    required this.cellBuilder,
    this.width,
    this.alignment = Alignment.centerLeft,
    this.sortable = false,
  });

  final String label;
  final Widget Function(T row) cellBuilder;
  final double? width;
  final Alignment alignment;
  final bool sortable;
}

class AppDataTable<T> extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.emptyWidget,
    this.rowHeight = 52.0,
    this.headerHeight = 48.0,
  });

  final List<AppDataColumn<T>> columns;
  final List<T> rows;
  final ValueChanged<T>? onRowTap;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int columnIndex, bool ascending)? onSort;
  final Widget? emptyWidget;
  final double rowHeight;
  final double headerHeight;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: appTheme.cardBorder),
        borderRadius: AppRadius.radiusMd,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.radiusMd,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double totalFixedWidth = columns.fold<double>(
              0.0,
              (sum, col) => sum + (col.width ?? 120.0),
            );

            final targetWidth = totalFixedWidth > constraints.maxWidth
                ? totalFixedWidth
                : constraints.maxWidth;

            final tableContent = SizedBox(
              width: targetWidth,
              child: Column(
                children: [
                  // Header
                  Container(
                    height: headerHeight,
                    color: appTheme.inputBackground,
                    child: Row(
                      children: List.generate(columns.length, (i) {
                        final col = columns[i];
                        final isSorted = sortColumnIndex == i;
                        return _buildHeaderCell(
                          col,
                          i,
                          isSorted,
                          appTheme,
                          context,
                        );
                      }),
                    ),
                  ),
                  Divider(height: 1, color: appTheme.cardBorder),
                  // Rows
                  if (rows.isEmpty)
                    emptyWidget ??
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Center(
                            child: Text(
                              'No data',
                              style: AppTypography.bodyMedium.copyWith(
                                color: appTheme.subtleText,
                              ),
                            ),
                          ),
                        )
                  else
                    ...List.generate(rows.length, (ri) {
                      final row = rows[ri];
                      final isEven = ri.isEven;
                      return GestureDetector(
                        onTap: onRowTap != null ? () => onRowTap!(row) : null,
                        child: Container(
                          height: rowHeight,
                          color: isEven
                              ? Colors.transparent
                              : appTheme.inputBackground.withValues(alpha: 0.5),
                          child: Row(
                            children: columns.map((col) {
                              return _buildDataCell(
                                col,
                                col.cellBuilder(row),
                                appTheme,
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: tableContent,
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCell(
    AppDataColumn<T> col,
    int index,
    bool isSorted,
    AppThemeExtension appTheme,
    BuildContext context,
  ) {
    Widget label = Text(
      col.label,
      style: AppTypography.bodySmall.copyWith(
        color: appTheme.subtleText,
        fontWeight: FontWeight.w600,
      ),
      overflow: TextOverflow.ellipsis,
    );

    if (col.sortable && onSort != null) {
      label = GestureDetector(
        onTap: () => onSort!(index, isSorted ? !sortAscending : true),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: label),
            if (isSorted)
              Icon(
                sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: appTheme.primary,
              ),
          ],
        ),
      );
    }

    return col.width != null
        ? SizedBox(
            width: col.width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Align(alignment: col.alignment, child: label),
            ),
          )
        : Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Align(alignment: col.alignment, child: label),
            ),
          );
  }

  Widget _buildDataCell(
    AppDataColumn<T> col,
    Widget cell,
    AppThemeExtension appTheme,
  ) {
    return col.width != null
        ? SizedBox(
            width: col.width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Align(alignment: col.alignment, child: cell),
            ),
          )
        : Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Align(alignment: col.alignment, child: cell),
            ),
          );
  }
}
