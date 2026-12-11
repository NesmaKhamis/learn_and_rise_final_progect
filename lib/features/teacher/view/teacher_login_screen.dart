import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_arrow.dart';
import '../../../data/models/models.dart';
import '../controllers/teacher_login_controller.dart';

/// Dedicated restricted teacher login (role-separated entry to the portal):
/// school-issued **Teacher Code** (`T-MATH-01`) + **Secret Code**, verified
/// against active `teachers` records. There is no open registration;
/// students/unauthenticated users cannot skip this screen to reach the
/// portal.
class TeacherLoginScreen extends StatefulWidget {
  const TeacherLoginScreen({super.key, this.controller});

  /// Optional pre-built controller (tests / DI); the route binding creates
  /// the production one.
  final TeacherLoginController? controller;

  @override
  State<TeacherLoginScreen> createState() => _TeacherLoginScreenState();
}

class _TeacherLoginScreenState extends State<TeacherLoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _secretController = TextEditingController();

  late final TeacherLoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        (Get.isRegistered<TeacherLoginController>()
            ? Get.find<TeacherLoginController>()
            : Get.put<TeacherLoginController>(TeacherLoginController()));
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final TeacherModel? teacher = await _controller.signInWithTeacherCode(
      teacherCode: _identifierController.text,
      passcode: _secretController.text,
    );
    if (teacher == null || !mounted) return;
    HapticFeedback.mediumImpact();
    _controller.goToPortal(teacher);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.parentTheme,
      child: Scaffold(
        backgroundColor: ParentColors.coolGrayBg,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.sectionSpacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildBackButton(),
                const SizedBox(height: AppSpacing.md),
                _buildHero(),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'تسجيل دخول المعلم',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                const Text(
                  'أدخل رمز المعلم ورمز الدخول السري المخصص لك من المدرسة للوصول إلى بوابة المعلم.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _TeacherLoginField(
                  label: 'رمز المعلم',
                  hint: 'T-MATH-01',
                  icon: Icons.badge_rounded,
                  controller: _identifierController,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: AppSpacing.cardSpacing),
                Obx(
                  () => _TeacherLoginField(
                    label: 'رمز الدخول السري',
                    hint: 'أدخل رمز الدخول السري الخاص بك',
                    icon: Icons.lock_rounded,
                    controller: _secretController,
                    obscureText: _controller.obscureSecret.value,
                    keyboardType: TextInputType.text,
                    suffixIcon: IconButton(
                      tooltip: 'إظهار/إخفاء كلمة المرور',
                      onPressed: _controller.toggleSecretVisibility,
                      icon: Icon(
                        _controller.obscureSecret.value
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 20,
                        color: ParentColors.mutedText,
                      ),
                    ),
                  ),
                ),
                Obx(() {
                  final String error = _controller.errorText.value;
                  if (error.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: _buildErrorBox(error),
                  );
                }),
                const SizedBox(height: AppSpacing.sectionSpacing),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _controller.isLoading.value ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: ParentColors.deepNavy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMedium,
                          ),
                        ),
                      ),
                      child: _controller.isLoading.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'تسجيل الدخول',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'حسابات المعلمين تُنشأ من إدارة المدرسة فقط — الدخول برمز المعلم ورمز الدخول السري المخصصين لك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: ParentColors.mutedText,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: ParentColors.whiteCard,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Get.back(),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: AppArrowIcon(
              direction: AppArrowDirection.back,
              color: ParentColors.deepNavy,
              size: AppArrowSizes.lg,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Center(
      child: Container(
        width: 84,
        height: 84,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: <Color>[ParentColors.deepNavy, ParentColors.royalBlue],
          ),
        ),
        child: const Icon(Icons.school_rounded, size: 42, color: Colors.white),
      ),
    );
  }

  Widget _buildErrorBox(String error) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.elementSpacing),
      decoration: BoxDecoration(
        color: ParentColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: ParentColors.danger.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: ParentColors.danger,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ParentColors.danger,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherLoginField extends StatelessWidget {
  const _TeacherLoginField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ParentColors.deepNavy,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Container(
          decoration: BoxDecoration(
            color: ParentColors.whiteCard,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(color: ParentColors.border),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ParentColors.deepNavy,
            ),
            decoration: InputDecoration(
              hintText: hint,
              filled: false,
              hintStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: ParentColors.mutedText,
              ),
              prefixIcon: Icon(icon, color: ParentColors.royalBlue, size: 21),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.elementSpacing,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
