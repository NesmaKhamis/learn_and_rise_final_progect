import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_arrow.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_filter_chip.dart';
import '../widgets/parent_page.dart';
import '../widgets/parent_progress_bar.dart';
import '../widgets/parent_section_header.dart';

/// Child performance screen with timeframe filters, progress ring, and badges.
class ParentChildProgressScreen extends GetView<ParentController> {
  const ParentChildProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'متابعة الطفل',
      subtitle: 'الأداء الدراسي والتقدم خلال الفترة',
      navIndex: 1,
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
            Obx(() {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List<Widget>.generate(
                    ParentController.timeframeLabels.length,
                    (int index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 0 : AppSpacing.xs,
                        ),
                        child: ParentFilterChip(
                          label: ParentController.timeframeLabels[index],
                          selected: controller.selectedTimeframe.value == index,
                          onTap: () => controller.selectTimeframe(index),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(() {
              return _OverviewCard(
                snapshot: controller.progressSnapshot,
                timeframe: ParentController
                    .timeframeLabels[controller.selectedTimeframe.value],
                childName: controller.activeChild.name,
                childGrade: controller.activeChild.grade,
              );
            }),
            const SizedBox(height: AppSpacing.sm),
            Obx(() => _MetricRow(snapshot: controller.progressSnapshot)),
            const SizedBox(height: AppSpacing.sectionSpacing),
            const ParentSectionHeader(
              title: 'الأوسمة والإنجازات',
              subtitle: 'محطات مميزة في رحلة التعلم',
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() => _BadgeGrid(badges: controller.badges)),
            const SizedBox(height: AppSpacing.cardSpacing),
            _NextMilestoneCard(
              onOpenReport: () {
                controller.selectSubject(0);
                Get.offNamed(AppRoutes.parentReports);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.snapshot,
    required this.timeframe,
    required this.childName,
    this.childGrade = '',
  });

  final ParentProgressSnapshot snapshot;
  final String timeframe;
  final String childName;
  final String childGrade;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'مستوى التقدم العام',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      childGrade.isEmpty || childGrade == '—'
                          ? '$timeframe • $childName'
                          : '$timeframe • $childName • $childGrade',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: ParentColors.warning.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: ParentColors.warning,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${snapshot.streakDays} أيام',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: SizedBox(
              width: 154,
              height: 154,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: snapshot.overallPercent / 100,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: ParentColors.border.withValues(
                        alpha: 0.65,
                      ),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        ParentColors.royalBlue,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${snapshot.overallPercent}%',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: ParentColors.deepNavy,
                          height: 1.1,
                        ),
                      ),
                      const Text(
                        'مستوى التقدم',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: ParentColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: ParentColors.coolGrayBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              border: Border.all(color: ParentColors.border),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.emoji_events_outlined,
                  size: 15,
                  color: ParentColors.warning,
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'الأداء أعلى من متوسط الصف بنسبة 8%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: ParentColors.slateText,
                    ),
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.snapshot});

  final ParentProgressSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: _MetricCard(
            icon: Icons.event_available_rounded,
            value: '${snapshot.attendancePercent}%',
            label: 'الحضور والتتابع',
            color: ParentColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _MetricCard(
            icon: Icons.task_alt_rounded,
            value: '${snapshot.tasksDone}/${snapshot.tasksTotal}',
            label: 'المهام المكتملة',
            color: ParentColors.royalBlue,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _MetricCard(
            icon: Icons.leaderboard_outlined,
            value: snapshot.rankLabel,
            label: 'الترتيب في الصف',
            color: ParentColors.accentTeal,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ParentColors.deepNavy,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: ParentColors.mutedText,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.badges});

  final List<ParentBadge> badges;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.xs,
      crossAxisSpacing: AppSpacing.xs,
      childAspectRatio: 1.85,
      children: badges
          .map((ParentBadge badge) => _BadgeTile(badge: badge))
          .toList(),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final ParentBadge badge;

  @override
  Widget build(BuildContext context) {
    final bool earned = badge.isEarned;

    return ParentCard(
      padding: const EdgeInsets.all(10),
      backgroundColor: earned
          ? ParentColors.whiteCard
          : ParentColors.coolGrayBg,
      borderColor: earned
          ? badge.color.withValues(alpha: 0.22)
          : ParentColors.border,
      showShadow: earned,
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (earned ? badge.color : ParentColors.mutedText).withValues(
                alpha: 0.11,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              badge.icon,
              size: 18,
              color: earned ? badge.color : ParentColors.mutedText,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: earned
                        ? ParentColors.deepNavy
                        : ParentColors.slateText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            earned ? Icons.verified_rounded : Icons.lock_outline_rounded,
            size: 14,
            color: earned ? badge.color : ParentColors.mutedText,
          ),
        ],
      ),
    );
  }
}

class _NextMilestoneCard extends StatelessWidget {
  const _NextMilestoneCard({required this.onOpenReport});

  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      backgroundColor: const Color(0xFFEFF6FF),
      borderColor: ParentColors.royalBlue.withValues(alpha: 0.20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ParentColors.royalBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.flag_rounded,
                  size: 19,
                  color: ParentColors.royalBlue,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'الهدف القادم',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: ParentColors.royalBlue,
                      ),
                    ),
                    Text(
                      'بطل اللغة العربية',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ParentColors.royalBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: const Text(
                  '3 من 5',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.royalBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'أكمل 5 دروس أخرى في مادة اللغة العربية للحصول على الوسام.',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ParentColors.slateText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const ParentProgressBar(
            value: 0.6,
            color: ParentColors.royalBlue,
            trackColor: Color(0xFFDBEAFE),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: onOpenReport,
              style: TextButton.styleFrom(
                foregroundColor: ParentColors.royalBlue,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('عرض تقرير اللغة العربية'),
                  SizedBox(width: 3),
                  AppArrowIcon(
                    direction: AppArrowDirection.forward,
                    size: AppArrowSizes.sm,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
