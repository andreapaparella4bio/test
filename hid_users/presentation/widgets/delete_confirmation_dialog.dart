import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:flutter/material.dart';

/// A reusable confirmation dialog for delete operations
///
/// Displays a warning icon and message, with Cancel and Delete buttons
/// Follows Material Design 3 patterns with proper accessibility
class DeleteConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? userName;
  final String? userIdentifier;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;

  const DeleteConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.userName,
    this.userIdentifier,
    required this.onConfirm,
    this.onCancel,
  });

  /// Show the delete confirmation dialog
  ///
  /// Returns true if user confirmed deletion, false if cancelled, null if dismissed
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String? userName,
    String? userIdentifier,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteConfirmationDialog(
        title: title,
        message: message,
        userName: userName,
        userIdentifier: userIdentifier,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusLG,
      ),
      backgroundColor: Palette.surfaceLight,
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      actionsPadding: EdgeInsets.zero,
      title: Container(
        padding: AppSpacing.paddingLG,
        decoration: BoxDecoration(
          color: Palette.errorLight,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.radiusLG),
            topRight: Radius.circular(AppSpacing.radiusLG),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Palette.error.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Palette.error,
                size: 28,
              ),
            ),
            AppSpacing.gapHorizontalMD,
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.headlineMedium.copyWith(
                  color: Palette.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      content: Container(
        width: 480,
        padding: AppSpacing.paddingLG,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (userName != null || userIdentifier != null) ...[
              Container(
                padding: AppSpacing.paddingMD,
                decoration: BoxDecoration(
                  color: Palette.grey50,
                  borderRadius: AppSpacing.borderRadiusMD,
                  border: Border.all(color: Palette.grey300),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      color: Palette.grey700,
                      size: 20,
                    ),
                    AppSpacing.gapHorizontalSM,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (userName != null)
                            Text(
                              userName!,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (userIdentifier != null) ...[
                            if (userName != null) AppSpacing.gapVerticalXS,
                            Text(
                              userIdentifier!,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Palette.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapVerticalMD,
            ],
            Text(
              message,
              style: AppTextStyles.bodyLarge.copyWith(
                color: Palette.textPrimary,
                height: 1.5,
              ),
            ),
            AppSpacing.gapVerticalMD,
            Container(
              padding: AppSpacing.paddingMD,
              decoration: BoxDecoration(
                color: Palette.warningLight,
                borderRadius: AppSpacing.borderRadiusMD,
                border: Border.all(color: Palette.warning.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Palette.warning,
                    size: 20,
                  ),
                  AppSpacing.gapHorizontalSM,
                  Expanded(
                    child: Text(
                      'This action cannot be undone.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Palette.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Container(
          padding: AppSpacing.paddingLG,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Palette.grey300, width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: Palette.grey700,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.button,
                ),
              ),
              AppSpacing.gapHorizontalMD,
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(
                  'Delete',
                  style: AppTextStyles.button,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.error,
                  foregroundColor: Palette.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderRadiusMD,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
