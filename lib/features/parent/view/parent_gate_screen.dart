import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/parent_gate_controller.dart';

/// Secure entry point for the parent experience.
///
/// Children are kept out with a four-digit adult PIN; parents may also
/// continue with their Google account. There is deliberately no demo-code
/// hint and no email form on this screen.
class ParentGateScreen extends GetView<ParentGateController> {
  const ParentGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.parentTheme,
      child: Scaffold(
        backgroundColor: ParentColors.deepNavy,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[ParentColors.deepNavy, Color(0xFF334155)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _buildBrand(),
                      const SizedBox(height: AppSpacing.lg),
                      _buildGateCard(context),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () =>
                            Get.offAllNamed(AppRoutes.userSelection),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('العودة لاختيار الحساب'),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 12,
                            color: Colors.white38,
                          ),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'بيانات ولي الأمر محمية ولا يمكن للطفل الوصول إليها.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white38,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white24),
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Learn & Rise',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              'بوابة متابعة ولي الأمر',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white60,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGateCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding,
      ),
      decoration: BoxDecoration(
        color: ParentColors.whiteCard,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: ParentColors.royalBlue.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_person_rounded,
              size: 28,
              color: ParentColors.royalBlue,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'تحقق من هوية ولي الأمر',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: ParentColors.deepNavy,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'أدخل رمز الدخول المكوّن من 4 أرقام للوصول إلى لوحة متابعة أبنائك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: ParentColors.mutedText,
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildPinRow(),
          const SizedBox(height: AppSpacing.xs),
          _buildStatusRow(),
          const SizedBox(height: AppSpacing.md),
          _buildKeypad(),
          const SizedBox(height: AppSpacing.md),
          const _OrDivider(),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showGoogleSignIn(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: ParentColors.deepNavy,
                side: const BorderSide(color: ParentColors.border, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(
                Icons.g_mobiledata_rounded,
                size: 24,
                color: ParentColors.royalBlue,
              ),
              label: const Text('المتابعة عبر Google'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinRow() {
    return Obx(() {
      final int filled = controller.pin.value.length;
      final bool hasError = controller.hasError.value;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(ParentGateController.pinLength, (
          int index,
        ) {
          final bool isFilled = index < filled;
          final Color borderColor = hasError
              ? ParentColors.danger
              : isFilled
              ? ParentColors.royalBlue
              : ParentColors.border;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 48,
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: hasError
                  ? ParentColors.danger.withValues(alpha: 0.05)
                  : isFilled
                  ? ParentColors.royalBlue.withValues(alpha: 0.05)
                  : ParentColors.coolGrayBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: borderColor,
                width: isFilled || hasError ? 1.7 : 1,
              ),
            ),
            child: Center(
              child: isFilled
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: hasError
                            ? ParentColors.danger
                            : ParentColors.royalBlue,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          );
        }),
      );
    });
  }

  Widget _buildStatusRow() {
    return Obx(() {
      if (controller.hasError.value) {
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.error_outline_rounded,
              size: 14,
              color: ParentColors.danger,
            ),
            SizedBox(width: 5),
            Text(
              'الرمز غير صحيح، حاولي مرة أخرى',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: ParentColors.danger,
              ),
            ),
          ],
        );
      }

      if (controller.isVerifying.value) {
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: ParentColors.royalBlue,
              ),
            ),
            SizedBox(width: 7),
            Text(
              'جارٍ التحقق من الرمز...',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: ParentColors.slateText,
              ),
            ),
          ],
        );
      }

      // No demo-code hint: the status row simply keeps its height so the
      // keypad never jumps while typing.
      return const SizedBox(height: 18);
    });
  }

  Widget _buildKeypad() {
    const List<List<String>> rows = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', '9'],
      <String>['', '0', 'back'],
    ];

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: List<Widget>.generate(rows.length, (int rowIndex) {
          return Padding(
            padding: EdgeInsets.only(top: rowIndex == 0 ? 0 : 8),
            child: Row(
              children: List<Widget>.generate(3, (int columnIndex) {
                final String key = rows[rowIndex][columnIndex];
                final Widget child = key.isEmpty
                    ? const SizedBox.shrink()
                    : key == 'back'
                    ? _KeypadButton(
                        onTap: controller.removeLastDigit,
                        child: const Icon(
                          Icons.backspace_outlined,
                          size: 19,
                          color: ParentColors.slateText,
                        ),
                      )
                    : _KeypadButton(
                        onTap: () => controller.addDigit(key),
                        child: Text(
                          key,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: ParentColors.deepNavy,
                          ),
                        ),
                      );
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: columnIndex == 0 ? 0 : 5,
                      right: columnIndex == 2 ? 0 : 5,
                    ),
                    child: child,
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Future<void> _showGoogleSignIn(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Theme(
          data: AppTheme.parentTheme,
          child: AlertDialog(
            backgroundColor: ParentColors.whiteCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: const Row(
              children: <Widget>[
                Icon(
                  Icons.g_mobiledata_rounded,
                  color: ParentColors.royalBlue,
                  size: 28,
                ),
                SizedBox(width: 8),
                Text(
                  'الدخول عبر Google',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                  ),
                ),
              ],
            ),
            content: const Text(
              'سيتم فتح نافذة تسجيل الدخول الآمنة باستخدام حساب Google الخاص بولي الأمر.',
              style: TextStyle(
                fontSize: 13,
                color: ParentColors.slateText,
                height: 1.55,
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  controller.continueToDashboard();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: ParentColors.royalBlue,
                ),
                child: const Text('متابعة'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ParentColors.coolGrayBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ParentColors.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(child: Divider(color: ParentColors.border)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'أو',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ParentColors.mutedText,
            ),
          ),
        ),
        Expanded(child: Divider(color: ParentColors.border)),
      ],
    );
  }
}
