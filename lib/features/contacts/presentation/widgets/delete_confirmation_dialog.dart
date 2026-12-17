import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:flutter/material.dart';

/// Displays a square brutalist confirmation dialog before deleting [contact].
Future<bool?> showDeleteConfirmationDialog(
  BuildContext context, {
  required Contact contact,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => DeleteConfirmationDialog(contact: contact),
  );
}

/// Brutalist delete confirmation dialog with zero rounded corners.
class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({
    super.key,
    required this.contact,
  });

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.failed, width: 1.5),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: AppColors.failed,
                child: Text(
                  'CONFIRM DELETE',
                  style: AppTextStyles.monoLabel.copyWith(
                    color: AppColors.onFailed,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Delete ${contact.fullName}?',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 8),
              const Text(
                'This removes the contact locally and queues a delete operation when online.',
                style: AppTextStyles.bodySecondary,
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 260) {
                    return Column(
                      children: [
                        BlockButton(
                          label: 'DELETE',
                          variant: BlockButtonVariant.danger,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                        const SizedBox(height: 10),
                        BlockButton(
                          label: 'CANCEL',
                          variant: BlockButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: BlockButton(
                          label: 'CANCEL',
                          variant: BlockButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BlockButton(
                          label: 'DELETE',
                          variant: BlockButtonVariant.danger,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
