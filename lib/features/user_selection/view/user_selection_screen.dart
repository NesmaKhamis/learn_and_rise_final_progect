import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';

class UserSelectionScreen extends StatelessWidget {
  const UserSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.cardSpacing,
                AppSpacing.screenPadding,
                AppSpacing.elementSpacing,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.screenPadding,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHero(context),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      Text(
                        'من سيستخدم التطبيق اليوم؟',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 25.sp,
                          fontWeight: FontWeight.w800,
                          color: ChildColors.textDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'اختر دورك لنُجهّز لك التجربة المناسبة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      UserCard(
                        title: 'طالب/ة',
                        subtitle:
                            'استكشف الدروس والتحديات واجمع النجوم في مغامرتك اليومية.',
                        iconAsset: AppImagesConstants.studentIcon,
                        arrowColor: ChildColors.primaryOrange,
                        borderColor: ChildColors.primaryOrange,
                        backgroundColor: const Color(0xFFFFF3E0),
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          Get.toNamed(AppRoutes.studentLogin);
                        },
                      ),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      UserCard(
                        title: 'ولي أمر',
                        subtitle:
                            'تابع تقدّم طفلك، راجع التقارير، وادِر المواد والدروس بسهولة.',
                        iconAsset: AppImagesConstants.parentIcon,
                        arrowColor: ChildColors.skyBlue,
                        borderColor: ChildColors.skyBlue,
                        backgroundColor: const Color(0xFFE0F2FE),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Get.toNamed(AppRoutes.parentGate);
                        },
                      ),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      UserCard(
                        title: 'معلم/ة',
                        subtitle:
                            'تابع طلاب صفك، ابحث عن الأسماء، وأرسل ملاحظات فورية لأولياء الأمور.',
                        iconAsset: AppImagesConstants.teacherIcon,
                        arrowColor: ChildColors.mintGreen,
                        borderColor: ChildColors.mintGreen,
                        backgroundColor: const Color(0xFFECFDF5),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Get.toNamed(AppRoutes.teacherLogin);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return SizedBox(
      height: 172,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  ChildColors.skyBlue.withValues(alpha: 0.18),
                  ChildColors.skyBlue.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          Positioned(
            top: 4,
            left: 18,
            child: Icon(
              Icons.star_rounded,
              size: 26,
              color: ChildColors.sunnyYellow.withValues(alpha: 0.9),
            ),
          ),
          Positioned(
            bottom: 24,
            right: 14,
            child: Icon(
              Icons.auto_awesome,
              size: 22,
              color: ChildColors.primaryOrange.withValues(alpha: 0.8),
            ),
          ),
          Image.asset(
            AppImagesConstants.studentsGroup,
            height: 172,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.groups_rounded,
                size: 120,
                color: ChildColors.primaryOrange,
              );
            },
          ),
        ],
      ),
    );
  }
}
