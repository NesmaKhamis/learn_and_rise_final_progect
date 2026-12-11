import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_counter.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../core/widgets/entrance_animation.dart';
import '../../../core/widgets/student_avatar.dart';
import '../../../data/services/app_progress_service.dart';
import '../model/level_badges.dart';

/// «إنجازاتي» — badges, level & XP progression.
///
/// Everything is derived live from [AppProgressService]: the level card,
/// earned/locked badges with remaining requirements, and the counters all
/// rebuild the moment points/stars/completions change anywhere in the app.
/// Drawings remain available from Home quick card «رسوماتي» → drawing hub.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, this.showBottomNav = true});

  /// When hosted inside [ChildShellScreen] the shell already renders the
  /// bottom navigation bar, so it is hidden here to avoid a double bar.
  final bool showBottomNav;

  void _handleTab(int index) {
    if (index == 2) return;
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        Get.toNamed(AppRoutes.dashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.challenges);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppProgressService service = AppProgressService.instance;

    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      bottomNavigationBar: showBottomNav
          ? ChildBottomNav(currentIndex: 2, onTabSelected: _handleTab)
          : null,
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<bool>(
          valueListenable: service.hasStudentSession,
          builder: (BuildContext context, bool _, Widget? child) {
            return ValueListenableBuilder<AppProgressSnapshot>(
              valueListenable: service.progress,
              builder:
                  (
                    BuildContext context,
                    AppProgressSnapshot snapshot,
                    Widget? child,
                  ) {
                    return SingleChildScrollView(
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
                          _buildHeader(service, snapshot),
                          const SizedBox(height: AppSpacing.cardSpacing),
                          _buildLevelCard(snapshot),
                          const SizedBox(height: AppSpacing.cardSpacing),
                          _buildStatsRow(snapshot),
                          const SizedBox(height: AppSpacing.sectionSpacing),
                          _buildBadgesSection(context, snapshot, service),
                        ],
                      ),
                    );
                  },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
    AppProgressService service,
    AppProgressSnapshot snapshot,
  ) {
    final String displayName = service.activeStudentDisplayName;

    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[
                ChildColors.primaryOrange,
                ChildColors.sunnyYellow,
              ],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: ChildColors.primaryOrange.withValues(alpha: 0.24),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          // The student's actually-selected character (reactive), with a
          // clean face-icon fallback when none has been chosen yet.
          child: const StudentAvatar(size: 56),
        ),
        const SizedBox(width: AppSpacing.elementSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'إنجازاتي',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: ChildColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        _buildStarsPill(snapshot.totalStars),
      ],
    );
  }

  Widget _buildStarsPill(int stars) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.sunnyYellow.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.star_rounded,
            size: 17,
            color: ChildColors.sunnyYellow,
          ),
          const SizedBox(width: 3),
          AnimatedCounter(
            value: stars,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(AppProgressSnapshot snapshot) {
    final LevelProgressInfo info = levelForPoints(snapshot.totalPoints);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFFF8A00), Color(0xFFF59E0B)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.primaryOrange.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'مستواك الحالي',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.level.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${snapshot.totalPoints}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'نقطة',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.elementSpacing),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: info.progressToNext),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOut,
              builder: (BuildContext context, double progress, Widget? child) {
                return LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.28),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  '${info.pointsIntoLevel} نقطة في هذا المستوى',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  info.nextLevel == null
                      ? 'أعلى مستوى! 🏆'
                      : 'تبقّى ${info.pointsToNextLevel} نقطة إلى ${info.nextLevel!.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(AppProgressSnapshot snapshot) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _buildStatChip(
            icon: Icons.menu_book_rounded,
            color: ChildColors.skyBlue,
            value: snapshot.completedLessons,
            label: 'درس مكتمل',
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _buildStatChip(
            icon: Icons.emoji_events_rounded,
            color: ChildColors.primaryOrange,
            value: snapshot.completedChallenges,
            label: 'تحدي منجز',
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _buildStatChip(
            icon: Icons.assignment_turned_in_rounded,
            color: ChildColors.mintGreen,
            value: snapshot.completedHomeworks,
            label: 'واجب منجز',
          ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required Color color,
    required int value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          AnimatedCounter(
            value: value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: ChildColors.textDark,
              height: 1.1,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: ChildColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(
    BuildContext context,
    AppProgressSnapshot snapshot,
    AppProgressService service,
  ) {
    final List<ResolvedBadge> badges = badgeDefinitions
        .map(
          (BadgeDefinition definition) =>
              resolveBadge(definition, snapshot, service),
        )
        .toList();
    final int unlockedCount = badges
        .where((ResolvedBadge badge) => badge.unlocked)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'الأوسمة والمستوى',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: ChildColors.textDark,
                    ),
                  ),
                  Text(
                    'اجمع الأوسمة بإكمال الدروس والتحديات والواجبات',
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: ChildColors.primaryOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                '$unlockedCount من ${badges.length} مفتوحة',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.primaryOrange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.cardSpacing),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.xs,
          crossAxisSpacing: AppSpacing.xs,
          childAspectRatio: 0.82,
          children: badges
              .asMap()
              .entries
              .map(
                (MapEntry<int, ResolvedBadge> entry) => EntranceAnimation(
                  index: entry.key,
                  child: _buildBadgeCard(entry.value),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBadgeCard(ResolvedBadge badge) {
    final BadgeDefinition definition = badge.definition;
    final Color accent = badge.unlocked
        ? definition.color
        : ChildColors.textMuted;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.elementSpacing),
      decoration: BoxDecoration(
        color: badge.unlocked ? ChildColors.cardWhite : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: badge.unlocked
              ? definition.color.withValues(alpha: 0.3)
              : ChildColors.divider,
          width: 1.4,
        ),
        boxShadow: badge.unlocked
            ? <BoxShadow>[
                BoxShadow(
                  color: definition.color.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // Celebratory pop when a badge is unlocked.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: badge.unlocked ? 0.55 : 1.0,
                  end: 1.0,
                ),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (BuildContext context, double scale, Widget? child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    badge.unlocked ? definition.icon : Icons.lock_rounded,
                    color: accent,
                    size: 24,
                  ),
                ),
              ),
              if (badge.unlocked)
                Positioned(
                  bottom: -2,
                  left: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: ChildColors.mintGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            definition.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: badge.unlocked
                  ? ChildColors.textDark
                  : ChildColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            badge.unlocked
                ? definition.description
                : definition.requirementLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.35,
              color: badge.unlocked
                  ? ChildColors.textMuted
                  : ChildColors.textMuted,
            ),
          ),
          const Spacer(),
          if (badge.unlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ChildColors.mintGreen.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 12,
                    color: ChildColors.mintGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'مفتوح',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: ChildColors.mintGreen,
                    ),
                  ),
                ],
              ),
            )
          else if (badge.remainingLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ChildColors.sunnyYellow.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                badge.remainingLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFB45309),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
