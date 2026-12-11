import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/success_celebration.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';

/// Asks the parent to confirm removing/unlinking [child].
///
/// The wording explains what happens behind the scenes so the parent knows
/// whether the child will be deleted or only detached from their account.
Future<bool> confirmRemoveChild(BuildContext context, ParentChild child) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: ParentColors.whiteCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'إزالة ${child.name}؟',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ParentColors.deepNavy,
          ),
        ),
        content: Text(
          'سيتم إلغاء ربط هذا الطفل بحسابك. إذا لم يكن مرتبطاً بأي ولي أمر '
          'آخر فسيُحذف حسابه وإشعاراته نهائياً، وإلا سيبقى حسابه لدى ولي '
          'الأمر الآخر.',
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: ParentColors.slateText,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: ParentColors.danger),
            child: const Text('إزالة'),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Confirms then removes [child], showing a friendly success animation.
Future<void> removeChildWithFeedback(
  BuildContext context,
  ParentController controller,
  ParentChild child,
) async {
  final bool confirmed = await confirmRemoveChild(context, child);
  if (!confirmed) return;

  final ParentChildRemovalResult result = await controller.removeChild(child);
  if (!context.mounted) return;

  if (!result.isSuccess) {
    Get.snackbar(
      'تعذرت الإزالة',
      result.error ?? 'حاول مرة أخرى.',
      backgroundColor: ParentColors.danger,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      return Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        decoration: const BoxDecoration(
          color: ParentColors.whiteCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SuccessCelebration(
              message: result.deletedStudent
                  ? 'تم حذف حساب ${child.name}'
                  : 'تم إلغاء ربط ${child.name}',
              subtitle: result.deletedStudent
                  ? 'لم يبقَ ولي أمر مرتبط بهذا الحساب، لذلك حُذف مع إشعاراته.'
                  : 'بقي حساب الطفل متاحاً لولي الأمر الآخر.',
              color: ParentColors.success,
              size: 64,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: ParentColors.deepNavy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  ),
                ),
                child: const Text('تم'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
