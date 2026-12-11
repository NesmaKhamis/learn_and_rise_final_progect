import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_images.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/animated_counter.dart';
import '../../core/widgets/app_arrow.dart';
import '../../core/widgets/child_bottom_nav.dart';
import '../../core/widgets/entrance_animation.dart';
import '../../core/widgets/student_avatar.dart';
import '../../data/services/app_progress_service.dart';
import 'controller/dashboard_controller.dart';
import 'view/widgets/surprise_box_dialog.dart';

/// Child home tab: a compact stats header, a continue-learning hero, a daily
/// goal banner and a two-column actions grid, all above the shared child nav.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.showBottomNav = true});

  /// When the dashboard is hosted by [ChildShellScreen] the shell already owns
  /// the navigation bar, so it is hidden here to avoid a double bar.
  final bool showBottomNav;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<DashboardController>();
    _controller = _ownsController
        ? Get.put(DashboardController())
        : Get.find<DashboardController>();

    // Keep the live stars/lessons up to date when the tab is opened directly.
    _refreshProgress();
  }

  Future<void> _refreshProgress() async {
    try {
      await AppProgressService.instance.initialize();
    } catch (_) {
      // Offline sessions simply keep the local progress snapshot.
    }
  }

  @override
  void dispose() {
    if (_ownsController && Get.isRegistered<DashboardController>()) {
      Get.delete<DashboardController>();
    }
    super.dispose();
  }

  void _handleTab(int index) {
    if (index == 0) return;
    HapticFeedback.selectionClick();
    switch (index) {
      case 1:
        Get.toNamed(AppRoutes.challenges);
        break;
      case 2:
        Get.toNamed(AppRoutes.achievements);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

  Future<void> _openContinueLearning() async {
    HapticFeedback.mediumImpact();
    Get.toNamed(AppRoutes.home);
  }

  Future<void> _openDrawings() async {
    HapticFeedback.selectionClick();
    Get.toNamed(AppRoutes.drawingHub);
  }

  Future<void> _showRewardDialog() async {
    HapticFeedback.mediumImpact();

    await Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sectionSpacing,
        ),
        child: SurpriseBoxDialog(
          alreadyClaimed: _controller.rewardClaimed.value,
          starsReward: DashboardController.dailyRewardStars,
          pointsReward: DashboardController.dailyRewardPoints,
          onClaim: _controller.claimDailyReward,
        ),
      ),
    );
    // Totals already updated reactively via AppProgressService; refresh
    // the local mirrors (claimed state, today progress) for the cards.
    _controller.rewardClaimed.value =
        AppProgressService.instance.hasClaimedSurpriseBoxToday;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: _DashboardBackground()),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.sm,
                AppSpacing.screenPadding,
                AppSpacing.sectionSpacing,
              ),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    EntranceAnimation(index: 0, child: _buildStatsHeader()),
                    const SizedBox(height: AppSpacing.cardSpacing),
                    // «إنجاز اليوم» comes first, right below the greeting card…
                    EntranceAnimation(
                      index: 1,
                      child: _buildDailyProgressBanner(),
                    ),
                    const SizedBox(height: AppSpacing.cardSpacing),
                    // …then the continue-learning hero «ابدأ رحلتك التعليمية».
                    EntranceAnimation(index: 2, child: _buildContinueHero()),
                    const SizedBox(height: AppSpacing.cardSpacing),
                    EntranceAnimation(index: 3, child: _buildActionsGrid()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.showBottomNav
          ? ChildBottomNav(currentIndex: 0, onTabSelected: _handleTab)
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------
  Widget _buildStatsHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Colors.white, Color(0xFFF0F9FF)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: ChildColors.skyBlue.withValues(alpha: 0.16),
          width: 1.4,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.skyBlue.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _buildAvatar(_controller.avatarPath.value),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'أهلاً بك يا بطل!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: ChildColors.textDark,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        _buildGradeBadge(_controller.gradeTitle.value),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            '${_controller.displayName.value} • مستعد لمغامرة اليوم؟',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: ChildColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ChildColors.sunnyYellow.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wb_sunny_rounded,
                  color: ChildColors.sunnyYellow,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.elementSpacing),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatPill(
                  icon: Icons.star_rounded,
                  iconColor: ChildColors.sunnyYellow,
                  animatedValue: _controller.displayedStars,
                  formatter: _formatNumber,
                  label: 'نجمة',
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: _StatPill(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: ChildColors.coralRed,
                  value: _controller.streakLabel,
                  label: 'شعلة التعلم',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String path) {
    return Container(
      width: 68,
      height: 68,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[ChildColors.primaryOrange, ChildColors.sunnyYellow],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.primaryOrange.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      // Selected character (reactive session avatar wins); [path] is the
      // controller's mirrored/profile avatar as fallback.
      child: StudentAvatar(size: 62, fallbackPath: path),
    );
  }

  Widget _buildGradeBadge(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: ChildColors.primaryOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.school_rounded,
            size: 12,
            color: ChildColors.primaryOrange,
          ),
          const SizedBox(width: 3),
          Text(
            title.isEmpty ? 'الصف الدراسي' : title,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.primaryOrange,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Continue learning hero
  // ---------------------------------------------------------------------------
  Widget _buildContinueHero() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: _openContinueLearning,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          // min-height instead of a fixed height so the text column can
          // grow on narrow screens / large font scales instead of overflowing.
          constraints: const BoxConstraints(minHeight: 162),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[Color(0xFF38BDF8), Color(0xFF2563EB)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -46,
                right: -26,
                child: _SoftCircle(
                  size: 150,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              Positioned(
                bottom: -54,
                left: -20,
                child: _SoftCircle(
                  size: 160,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'تابع رحلتك',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ابدأ رحلتك التعليمية',
                            style: TextStyle(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'افتح خريطة المواد واختر مغامرتك القادمة',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.92),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      'هيا نبدأ',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF1D4ED8),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const AppArrowIcon(
                                      direction: AppArrowDirection.forward,
                                      size: AppArrowSizes.xs,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '${_controller.completedLessons.value} درس مكتمل',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Image.asset(
                      AppImagesConstants.kidsReading,
                      width: 112,
                      height: 124,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return const Icon(
                              Icons.auto_stories_rounded,
                              size: 76,
                              color: Colors.white,
                            );
                          },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daily progress banner
  // ---------------------------------------------------------------------------
  Widget _buildDailyProgressBanner() {
    final int remaining = _controller.remainingTodayStars;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFFFFBEB), Color(0xFFFFEDD5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ChildColors.sunnyYellow.withValues(alpha: 0.42),
          width: 1.4,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.sunnyYellow.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ChildColors.sunnyYellow.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'إنجاز اليوم',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: ChildColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'اجمع ${DashboardController.dailyStarGoal} نجمة لتحصل على مكافأة إضافية',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: ChildColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ChildColors.cardWhite,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  '${_controller.todayStars.value}/${DashboardController.dailyStarGoal}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.elementSpacing),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _controller.dailyProgress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (BuildContext context, double progress, Widget? child) {
                return LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.white,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ChildColors.primaryOrange,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 7),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              remaining == 0
                  ? 'أكملت هدف اليوم، أحسنت! 🎉'
                  : 'تبقّى $remaining نجمة للوصول إلى هدف اليوم',
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w600,
                color: ChildColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick actions
  // ---------------------------------------------------------------------------
  Widget _buildActionsGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: _DashboardActionCard(
            title: 'صندوق المفاجآت',
            subtitle: _controller.rewardClaimed.value
                ? 'حصلت على مكافأتك'
                : 'مكافأة يومية',
            imagePath: 'assets/images/hdia1.png',
            gradientColors: const <Color>[Color(0xFFFFE4E6), Color(0xFFFECDD3)],
            accentColor: ChildColors.coralRed,
            iconFallback: Icons.card_giftcard_rounded,
            onTap: _showRewardDialog,
          ),
        ),
        const SizedBox(width: AppSpacing.cardSpacing),
        Expanded(
          child: _DashboardActionCard(
            title: 'رسوماتي',
            subtitle: 'ارسم ولون',
            imagePath: 'assets/images/7pen.png',
            gradientColors: const <Color>[Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
            accentColor: ChildColors.mintGreen,
            iconFallback: Icons.palette_rounded,
            onTap: _openDrawings,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  static String _formatNumber(int value) {
    final String digits = value.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

// -----------------------------------------------------------------------------
// Small shared widgets
// -----------------------------------------------------------------------------
class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.iconColor,
    this.value = '',
    this.animatedValue,
    this.formatter,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;

  /// When set, the value counts animately to this number.
  final int? animatedValue;
  final String Function(int value)? formatter;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (animatedValue != null)
                  AnimatedCounter(
                    value: animatedValue!,
                    formatter: formatter,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: ChildColors.textDark,
                      height: 1.2,
                    ),
                  )
                else
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: ChildColors.textDark,
                      height: 1.2,
                    ),
                  ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w500,
                    color: ChildColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardActionCard extends StatefulWidget {
  const _DashboardActionCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.gradientColors,
    required this.accentColor,
    required this.iconFallback,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final List<Color> gradientColors;
  final Color accentColor;
  final IconData iconFallback;
  final Future<void> Function() onTap;

  @override
  State<_DashboardActionCard> createState() => _DashboardActionCardState();
}

class _DashboardActionCardState extends State<_DashboardActionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: Container(
          height: 174,
          padding: const EdgeInsets.all(AppSpacing.elementSpacing),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: widget.gradientColors,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.8,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: widget.accentColor.withValues(alpha: 0.18),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Image.asset(
                  widget.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return Icon(
                          widget.iconFallback,
                          size: 38,
                          color: widget.accentColor,
                        );
                      },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  widget.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w600,
                    color: widget.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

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

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -50,
            right: -40,
            child: _SoftCircle(
              size: 190,
              color: ChildColors.primaryOrange.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            top: 220,
            left: -70,
            child: _SoftCircle(
              size: 170,
              color: ChildColors.skyBlue.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            bottom: 80,
            right: -50,
            child: _SoftCircle(
              size: 210,
              color: ChildColors.mintGreen.withValues(alpha: 0.07),
            ),
          ),
          Positioned(
            top: 130,
            left: 28,
            child: Icon(
              Icons.auto_awesome,
              size: 20,
              color: ChildColors.sunnyYellow.withValues(alpha: 0.45),
            ),
          ),
          Positioned(
            top: 330,
            right: 34,
            child: Icon(
              Icons.star_rounded,
              size: 18,
              color: ChildColors.coralRed.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
