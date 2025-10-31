import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:flutter/material.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final int itemsPerPage;
  final int currentPageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final Function(int) onPageSizeChange;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalResults,
    required this.itemsPerPage,
    required this.currentPageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onPageSizeChange,
  });

  @override
  Widget build(BuildContext context) {
    final startIndex = ((currentPage - 1) * itemsPerPage) + 1;
    final endIndex = (startIndex + itemsPerPage - 1).clamp(0, totalResults);

    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: Palette.surfaceLight,
        border: Border(
          top: BorderSide(color: Palette.grey300, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page size selector
          Row(
            children: [
              Text(
                'Items per page:',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Palette.textSecondary,
                ),
              ),
              AppSpacing.gapHorizontalSM,
              DropdownButton<int>(
                value: currentPageSize,
                underline: const SizedBox(),
                items: [20, 50, 100].map((size) {
                  return DropdownMenuItem<int>(
                    value: size,
                    child: Text(
                      size.toString(),
                      style: AppTextStyles.bodyMedium,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    onPageSizeChange(value);
                  }
                },
              ),
            ],
          ),

          // Page indicator
          Text(
            'Showing $startIndex-$endIndex of $totalResults',
            style: AppTextStyles.bodySmall.copyWith(
              color: Palette.textSecondary,
            ),
          ),

          // Navigation buttons
          Row(
            children: [
              Text(
                'Page $currentPage of $totalPages',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Palette.textSecondary,
                ),
              ),
              AppSpacing.gapHorizontalSM,
              IconButton(
                onPressed: hasPreviousPage ? onPreviousPage : null,
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous page',
                color: Palette.primary,
                disabledColor: Palette.grey300,
              ),
              IconButton(
                onPressed: hasNextPage ? onNextPage : null,
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next page',
                color: Palette.primary,
                disabledColor: Palette.grey300,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
