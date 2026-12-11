import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/grade/grade_onboarding.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/avatar_selection_screen/controller/avatar_selection_controller.dart';

class AvatarSelectionScreen extends StatefulWidget {
  const AvatarSelectionScreen({super.key});

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  late final AvatarSelectionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AvatarSelectionController());
  }

  @override
  void dispose() {
    Get.delete<AvatarSelectionController>();
    super.dispose();
  }

  Future<void> _confirmSelection() async {
    if (controller.isSaving.value) return;

    controller.isSaving.value = true;
    try {
      // Unified avatar persistence: reactive session state + local storage
      // + Firestore user doc (best-effort). Works for Firebase Auth users,
      // Firestore-student sessions — previously this only
      // saved for Firebase Auth users, leaving «حسابي» stale.
      await AppProgressService.instance.updateSelectedAvatar(
        controller.selected.avatarPath,
      );
    } catch (_) {
      if (mounted) {
        Get.snackbar(
          'تعذر حفظ الرفيق',
          'يمكنك المتابعة الآن وتغيير رفيقك لاحقاً من حسابك.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ChildColors.textDark,
          colorText: Colors.white,
          margin: const EdgeInsets.all(AppSpacing.cardSpacing),
          borderRadius: AppSpacing.radiusMedium,
        );
      }
    } finally {
      if (mounted) {
        controller.isSaving.value = false;
      }
    }

    if (!mounted) return;
    HapticFeedback.mediumImpact();

    // Opened explicitly to change the character (from «حسابي»): return to
    // the caller, whose avatar (and every other screen's) has already
    // updated reactively via the session avatar.
    final Object? arguments = Get.arguments;
    final bool isManualSwitch =
        arguments == 'manual_switch' ||
        (arguments is Map && arguments['manual'] == true);
    if (isManualSwitch) {
      Get.back();
      return;
    }

    // Grade already saved -> straight to Student Home; otherwise continue
    // to the one-time grade selection.
    final String route = GradeOnboarding.routeAfterAvatar(
      hasSavedGrade: AppProgressService.instance.hasCompletedGradeSelection,
    );
    if (route == AppRoutes.homeShell) {
      Get.offAllNamed(route);
    } else {
      Get.toNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -60,
            right: -40,
            child: _Blob(
              size: 180,
              color: ChildColors.skyBlue.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            top: 180,
            left: -70,
            child: _Blob(
              size: 170,
              color: ChildColors.primaryOrange.withValues(alpha: 0.1),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -50,
            child: _Blob(
              size: 200,
              color: ChildColors.mintGreen.withValues(alpha: 0.12),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.elementSpacing,
                AppSpacing.screenPadding,
                AppSpacing.sectionSpacing,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.xs),
                  Obx(() => _buildPedestal(controller.selected)),
                  const SizedBox(height: AppSpacing.elementSpacing),
                  Obx(
                    () => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                            );
                          },
                      child: _TitlePreview(
                        key: ValueKey<int>(controller.selectedIndex.value),
                        title: controller.selected.title,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  _buildSelector(),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  Obx(() => _buildConfirmButton()),
                  const SizedBox(height: AppSpacing.elementSpacing),
                  Text(
                    'يمكنك تغيير رفيقك لاحقاً من صفحة حسابك',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: ChildColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: <Widget>[
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ChildColors.cardWhite,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const AppArrowIcon(
              direction: AppArrowDirection.back,
              color: ChildColors.textDark,
              size: AppArrowSizes.lg,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.elementSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'اختر رفيقك',
                style: TextStyle(
                  fontSize: 25.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                  height: 1.25,
                ),
              ),
              Text(
                'من سيرافقك في مغامرة التعلم؟',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: ChildColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPedestal(AvatarOption avatar) {
    return SizedBox(
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _ring(size: 286, color: ChildColors.skyBlue.withValues(alpha: 0.1)),
          _ring(
            size: 244,
            color: ChildColors.primaryOrange.withValues(alpha: 0.1),
          ),
          Container(
            width: 196,
            height: 196,
            decoration: BoxDecoration(
              color: ChildColors.cardWhite,
              shape: BoxShape.circle,
              border: Border.all(
                color: ChildColors.primaryOrange.withValues(alpha: 0.18),
                width: 2,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: ChildColors.primaryOrange.withValues(alpha: 0.24),
                  blurRadius: 34,
                  spreadRadius: 2,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  blurRadius: 8,
                  offset: const Offset(-4, -4),
                ),
              ],
            ),
          ),
          ClipOval(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: Image.asset(
                avatar.avatarPath,
                key: ValueKey<int>(avatar.id),
                width: 156,
                height: 156,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.face_rounded,
                    size: 100,
                    color: ChildColors.primaryOrange,
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 48,
            child: Icon(
              Icons.star_rounded,
              size: 24,
              color: ChildColors.sunnyYellow.withValues(alpha: 0.95),
            ),
          ),
          Positioned(
            top: 76,
            right: 40,
            child: Icon(
              Icons.auto_awesome,
              size: 20,
              color: ChildColors.skyBlue.withValues(alpha: 0.9),
            ),
          ),
          Positioned(
            bottom: 42,
            left: 58,
            child: Icon(
              Icons.auto_awesome,
              size: 16,
              color: ChildColors.coralRed.withValues(alpha: 0.8),
            ),
          ),
          Positioned(
            bottom: 34,
            right: 62,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: ChildColors.primaryOrange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ChildColors.primaryOrange.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'اختر شكلك المفضل',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: ChildColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.elementSpacing),
        SizedBox(
          height: 76,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        AvatarSelectionController.avatars.length,
                        (int index) => _buildAvatarChip(index),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarChip(int index) {
    final AvatarOption avatar = AvatarSelectionController.avatars[index];
    final bool isSelected = controller.selectedIndex.value == index;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        controller.select(index);
      },
      child: AnimatedScale(
        scale: isSelected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: Container(
          width: 72,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: ChildColors.cardWhite,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? ChildColors.primaryOrange
                        : ChildColors.divider,
                    width: isSelected ? 3 : 1.5,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: isSelected
                          ? ChildColors.primaryOrange.withValues(alpha: 0.3)
                          : Colors.black.withValues(alpha: 0.05),
                      blurRadius: isSelected ? 14 : 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    avatar.avatarPath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.face_rounded,
                        color: ChildColors.primaryOrange,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isSaving.value ? null : _confirmSelection,
        style: ElevatedButton.styleFrom(
          backgroundColor: ChildColors.primaryOrange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: ChildColors.primaryOrange.withValues(
            alpha: 0.55,
          ),
          elevation: 6,
          shadowColor: ChildColors.primaryOrange.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        child: controller.isSaving.value
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'انطلق مع رفيقك',
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const AppArrowIcon(
                    direction: AppArrowDirection.forward,
                    size: AppArrowSizes.md,
                  ),
                ],
              ),
      ),
    );
  }
}

/// Prominent companion title shown in the preview area. There is
/// deliberately no personal name anywhere in the picker — the selected
/// companion is identified by this title alone, cross-faded whenever the
/// selection changes.
class _TitlePreview extends StatelessWidget {
  const _TitlePreview({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: ChildColors.primaryOrange,
          ),
          const SizedBox(width: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
