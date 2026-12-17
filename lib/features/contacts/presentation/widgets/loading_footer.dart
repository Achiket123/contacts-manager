import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:flutter/material.dart';

/// Infinite-scroll list footer displaying pagination progress, end-of-list
/// summary, or an inline pagination retry action.
class LoadingFooter extends StatelessWidget {
  const LoadingFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.totalLoaded,
    this.errorMessage,
    this.onRetry,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final int totalLoaded;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.failed, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage!,
              style: AppTextStyles.bodySecondary.copyWith(
                color: AppColors.failed,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 10),
              BlockButton(
                label: 'RETRY PAGE',
                onPressed: onRetry,
                variant: BlockButtonVariant.secondary,
                expanded: false,
              ),
            ],
          ],
        ),
      );
    }

    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'LOADING MORE...',
              style: AppTextStyles.monoLabel.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
        child: Center(
          child: Text(
            'END OF DIRECTORY // $totalLoaded CONTACTS',
            textAlign: TextAlign.center,
            style: AppTextStyles.monoCaption,
          ),
        ),
      );
    }

    return const SizedBox(height: 24);
  }
}
