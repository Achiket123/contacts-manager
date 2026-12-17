import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Visual variant for [BlockButton].
enum BlockButtonVariant {
  primary,
  secondary,
  danger,
}

/// Brutalist flat rectangular button with thick borders and zero corner radius.
class BlockButton extends StatelessWidget {
  const BlockButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BlockButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final BlockButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    final (Color bg, Color fg, Color border) = switch (variant) {
      BlockButtonVariant.primary => isDisabled
          ? (
              AppColors.surfaceElevated,
              AppColors.textMuted,
              AppColors.border,
            )
          : (
              AppColors.accent,
              AppColors.onAccent,
              AppColors.accent,
            ),
      BlockButtonVariant.secondary => isDisabled
          ? (
              AppColors.surface,
              AppColors.textMuted,
              AppColors.border,
            )
          : (
              AppColors.surfaceElevated,
              AppColors.textPrimary,
              AppColors.borderStrong,
            ),
      BlockButtonVariant.danger => isDisabled
          ? (
              AppColors.surface,
              AppColors.textMuted,
              AppColors.border,
            )
          : (
              AppColors.failed,
              AppColors.onFailed,
              AppColors.failed,
            ),
    };

    final content = Ink(
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 1.5),
        borderRadius: BorderRadius.zero,
      ),
      child: InkWell(
        onTap: isDisabled ? null : onPressed,
        borderRadius: BorderRadius.zero,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(fg),
                    ),
                  ),
                  const SizedBox(width: 10),
                ] else if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.button.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: Material(color: Colors.transparent, child: content));
    }
    return Material(color: Colors.transparent, child: content);
  }
}
