import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/grade/grade_onboarding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_arrow.dart';
import '../controller/level_selection_controller.dart';
import 'widgets/level_card.dart';

/// Onboarding step where the child picks a school grade.
///
/// The selection is kept in [LevelSelectionController] and the child is sent
/// straight to the dashboard through GetX.
class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  late final LevelSelectionController _controller;

  /// True when the screen was opened explicitly (from profile/settings) to
  /// switch grades, rather than as part of first-time onboarding.
  bool get _isManualSwitch {
    final Object? arguments = Get.arguments;
    if (arguments == 'manual_switch') return true;
    if (arguments is Map && arguments['manual'] == true) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<LevelSelectionController>()
        ? Get.find<LevelSelectionController>()
        : Get.put(LevelSelectionController(), permanent: true);
    _controller.syncFromSavedGrade();
  }

  Future<void> _chooseGrade(int index) async {
    if (_controller.isSaving.value) return;
    await _controller.chooseGrade(index);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    if (_isManualSwitch) {
      // Manual switch from profile/settings: return to the calling screen,
      // whose grade label rebuilds from the saved grade automatically.
      Get.back();
    } else {
      Get.offAllNamed(GradeOnboarding.routeAfterGradeSelection());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -80,
            right: -60,
            child: _Blob(
              size: 210,
              color: ChildColors.skyBlue.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            top: 300,
            left: -80,
            child: _Blob(
              size: 190,
              color: ChildColors.primaryOrange.withValues(alpha: 0.09),
            ),
          ),
          SafeArea(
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
                  _buildTopBar(),
                  const SizedBox(height: AppSpacing.cardSpacing),
                  _buildHero(),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'الصفوف الدراسية',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            color: ChildColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ChildColors.primaryOrange.withValues(
                            alpha: 0.1,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          '٣ مستويات',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: ChildColors.primaryOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.elementSpacing),
                  ...List<Widget>.generate(
                    LevelSelectionController.grades.length,
                    (int index) {
                      final GradeOption grade =
                          LevelSelectionController.grades[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom:
                              index ==
                                  LevelSelectionController.grades.length - 1
                              ? 0
                              : AppSpacing.elementSpacing,
                        ),
                        child: LevelCard(
                          title: grade.title,
                          subtitle: grade.subtitle,
                          levelLabel: grade.levelLabel,
                          imagePath: grade.imagePath,
                          gradientColors: grade.gradientColors,
                          accentColor: grade.accentColor,
                          onTap: () => _chooseGrade(index),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  Text(
                    'يمكنك تغيير الصف الدراسي لاحقاً من صفحة حسابك',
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

  Widget _buildTopBar() {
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
                'Learn & Rise',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                ),
              ),
              Text(
                'تعلّم • العب • انجح',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: ChildColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: ChildColors.cardWhite,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome,
                size: 15,
                color: ChildColors.sunnyYellow,
              ),
              const SizedBox(width: 5),
              Text(
                'مغامرة',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: ChildColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHero() {
    return Container(
      height: 154,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFEFF8FF), Color(0xFFFFF7ED)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: ChildColors.skyBlue.withValues(alpha: 0.18),
          width: 1.4,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.skyBlue.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -40,
            left: -30,
            child: _Blob(
              size: 140,
              color: ChildColors.skyBlue.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: -46,
            right: -24,
            child: _Blob(
              size: 150,
              color: ChildColors.primaryOrange.withValues(alpha: 0.1),
            ),
          ),
          const Positioned(
            top: 18,
            left: 20,
            child: Icon(
              Icons.star_rounded,
              size: 20,
              color: ChildColors.sunnyYellow,
            ),
          ),
          const Positioned(
            bottom: 26,
            left: 90,
            child: Icon(
              Icons.auto_awesome,
              size: 16,
              color: ChildColors.coralRed,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'اختر صفك الدراسي',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ChildColors.textDark,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'سنُخصص لك الدروس والتحديات المناسبة لعمرك، لتبدأ مغامرتك بثقة.',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Image.asset(
                  AppImagesConstants.studentsGroup,
                  height: 126,
                  fit: BoxFit.contain,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const Icon(
                          Icons.groups_rounded,
                          size: 90,
                          color: ChildColors.primaryOrange,
                        );
                      },
                ),
              ],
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
