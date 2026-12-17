import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:flutter/material.dart';

/// Square-cornered status badge displaying a contact's [SyncStatus].
class SyncBadge extends StatelessWidget {
  const SyncBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final SyncStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      SyncStatus.synced => AppColors.synced,
      SyncStatus.pending => AppColors.pending,
      SyncStatus.failed => AppColors.failed,
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: color, width: 1),
        borderRadius: BorderRadius.zero,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 6 : 8,
            height: compact ? 6 : 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.zero,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: AppTextStyles.monoLabel.copyWith(
              color: color,
              fontSize: compact ? 10 : 11,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
