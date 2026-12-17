import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:flutter/material.dart';

/// Full-area brutalist loading state.
class BlockLoadingView extends StatelessWidget {
  const BlockLoadingView({
    super.key,
    this.message = 'LOADING CONTACTS...',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.borderStrong, width: 1.5),
            borderRadius: BorderRadius.zero,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppTextStyles.monoLabel.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-area brutalist empty state with optional action button.
class BlockEmptyView extends StatelessWidget {
  const BlockEmptyView({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.tag = 'EMPTY',
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.borderStrong, width: 1.5),
            borderRadius: BorderRadius.zero,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  border: Border.all(color: AppColors.border, width: 1),
                  borderRadius: BorderRadius.zero,
                ),
                child: Text(
                  tag.toUpperCase(),
                  style: AppTextStyles.monoCaption.copyWith(
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: AppTextStyles.bodySecondary,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                BlockButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: BlockButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-area brutalist error state with retry action.
class BlockErrorView extends StatelessWidget {
  const BlockErrorView({
    super.key,
    required this.title,
    required this.message,
    this.retryLabel = 'RETRY',
    this.onRetry,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.failed, width: 1.5),
            borderRadius: BorderRadius.zero,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: AppColors.failed,
                child: Text(
                  'ERROR',
                  style: AppTextStyles.monoLabel.copyWith(
                    color: AppColors.onFailed,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: AppTextStyles.bodySecondary,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 18),
                BlockButton(
                  label: retryLabel,
                  onPressed: onRetry,
                  variant: BlockButtonVariant.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
