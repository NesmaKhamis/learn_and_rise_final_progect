import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/student_avatar.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/add_child_dialog.dart';
import '../widgets/parent_activity_chart.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_kpi_card.dart';
import '../widgets/parent_page.dart';
import '../widgets/parent_section_header.dart';
import '../widgets/remove_child_dialog.dart';

/// Parent home dashboard: child switcher, KPIs, and learning activity.
class ParentDashboardScreen extends GetView<ParentController> {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'لوحة ولي الأمر',
      subtitle: 'متابعة رحلة أبنائك التعليمية',
      navIndex: 0,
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
            const _WelcomeBanner(),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(
              () => _ChildSwitcherBar(
                children: controller.switcherChildren,
                activeChildId: controller.activeChild.id,
                onSelect: (String id) {
                  final int index = controller.children.indexWhere(
                    (ParentChild child) => child.id == id,
                  );
                  if (index >= 0) controller.selectChild(index);
                },
                onAdd: () => showAddChildDialog(context, controller),
                onRemove: (ParentChild child) =>
                    removeChildWithFeedback(context, controller, child),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() {
              final ParentChild child = controller.activeChild;
              // Accessibility-aware child-switch animation.
              final bool reduceMotion = MediaQuery.of(
                context,
              ).disableAnimations;
              return AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder:
                    (Widget childWidget, Animation<double> anim) {
                      final Animation<Offset> slide = Tween<Offset>(
                        begin: const Offset(0.10, 0),
                        end: Offset.zero,
                      ).animate(anim);
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: slide,
                          child: childWidget,
                        ),
                      );
                    },
                child: _ActiveChildCard(
                  key: ValueKey<String>(child.id),
                  child: child,
                  onCopy: () => controller.copyLoginCode(child.loginCode),
                  onRemove: child.id == 'none'
                      ? null
                      : () =>
                            removeChildWithFeedback(context, controller, child),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.sectionSpacing),
            const ParentSectionHeader(
              title: 'ملخص الأداء',
              subtitle: 'أرقام سريعة عن نشاط الطفل الحالي',
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() {
              final ParentChild child = controller.activeChild;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: ParentKpiCard(
                      icon: Icons.timer_outlined,
                      value: '${child.dailyMinutes} د',
                      label: 'وقت التعلم اليوم',
                      color: ParentColors.info,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: ParentKpiCard(
                      icon: Icons.task_alt_rounded,
                      value: '${child.overallCompletion}%',
                      label: 'نسبة الإنجاز الكلية',
                      color: ParentColors.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: ParentKpiCard(
                      icon: Icons.local_fire_department_rounded,
                      value: '${child.streakDays} أيام',
                      label: 'التتابع الأسبوعي',
                      color: ParentColors.warning,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(
              () => _WeeklyActivityCard(
                values: controller.weeklyActivityValues,
                trendLabel: controller.weeklyTrendLabel,
                highlightIndex: controller.todayIndex,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal bar listing every linked child plus an add button. Switching
/// updates the active child, and every card below follows through `Obx`.
class _ChildSwitcherBar extends StatelessWidget {
  const _ChildSwitcherBar({
    required this.children,
    required this.activeChildId,
    required this.onSelect,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ParentChild> children;
  final String activeChildId;
  final ValueChanged<String> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<ParentChild> onRemove;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: <Widget>[
          for (final ParentChild child in children) ...<Widget>[
            _ChildSwitchChip(
              child: child,
              selected: child.id == activeChildId,
              onTap: () => onSelect(child.id),
              onLongPress: () => onRemove(child),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          _AddChildChip(onTap: onAdd),
        ],
      ),
    );
  }
}

class _ChildSwitchChip extends StatelessWidget {
  const _ChildSwitchChip({
    required this.child,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final ParentChild child;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: child.name,
      hint: 'اضغط مطولاً لإزالة الطفل',
      child: Material(
        color: selected ? ParentColors.royalBlue : ParentColors.whiteCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: selected ? ParentColors.royalBlue : ParentColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.20)
                        : child.accent.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    child.initial,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : child.accent,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 100),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        child.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? Colors.white
                              : ParentColors.deepNavy,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        child.grade,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? Colors.white.withValues(alpha: 0.78)
                              : ParentColors.mutedText,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected) ...<Widget>[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddChildChip extends StatelessWidget {
  const _AddChildChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ParentColors.whiteCard,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: ParentColors.royalBlue.withValues(alpha: 0.38),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.add_circle_outline_rounded,
                size: 17,
                color: ParentColors.royalBlue,
              ),
              SizedBox(width: 5),
              Text(
                'إضافة طفل',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ParentColors.royalBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[ParentColors.deepNavy, Color(0xFF334155)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x240F172A),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: const Text(
                    'مساحة ولي الأمر',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'مرحباً بك في لوحة متابعة ولي الأمر',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'نظرة شاملة على تقدم أبنائك، الواجبات، والتقارير الأسبوعية.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.62),
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChildCard extends StatelessWidget {
  const _ActiveChildCard({
    super.key,
    required this.child,
    required this.onCopy,
    required this.onRemove,
  });

  final ParentChild child;
  final VoidCallback onCopy;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: child.accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: child.accent.withValues(alpha: 0.22),
                  ),
                ),
                child: child.avatarPath != null && child.avatarPath!.isNotEmpty
                    ? StudentAvatar(
                        size: 48,
                        fallbackPath: child.avatarPath!,
                        preferSessionAvatar: false,
                      )
                    : Text(
                        child.initial,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: child.accent,
                          height: 1,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      child.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.school_outlined,
                          size: 13,
                          color: ParentColors.mutedText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            child.grade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: ParentColors.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ParentColors.success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 11,
                      color: ParentColors.success,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'مرتبط',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: ParentColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.only(left: 10, right: 4),
            decoration: BoxDecoration(
              color: ParentColors.coolGrayBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              border: Border.all(color: ParentColors.border),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.badge_outlined,
                  size: 15,
                  color: ParentColors.slateText,
                ),
                const SizedBox(width: 6),
                const Text(
                  'رمز الطالب',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    child.loginCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: ParentColors.deepNavy,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onCopy,
                  tooltip: 'نسخ رمز الطالب',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.content_copy_rounded,
                    size: 16,
                    color: ParentColors.royalBlue,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    onPressed: onRemove,
                    tooltip: 'إزالة الطفل من الحساب',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.person_remove_alt_1_rounded,
                      size: 16,
                      color: ParentColors.danger,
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

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard({
    required this.values,
    required this.trendLabel,
    required this.highlightIndex,
  });

  final List<double> values;
  final String trendLabel;
  final int highlightIndex;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'نشاط التعلم هذا الأسبوع',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'دقائق التعلم اليومية',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: ParentColors.success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 12,
                      color: ParentColors.success,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      trendLabel,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ParentActivityChart(values: values, highlightIndex: highlightIndex),
        ],
      ),
    );
  }
}
