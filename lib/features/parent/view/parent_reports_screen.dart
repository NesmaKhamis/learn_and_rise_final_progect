import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_filter_chip.dart';
import '../widgets/parent_page.dart';
import '../widgets/parent_progress_bar.dart';
import '../widgets/parent_section_header.dart';

/// Subject analytics reports with reactive subject tabs and performance bars.
class ParentReportsScreen extends GetView<ParentController> {
  const ParentReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'تقارير المواد',
      subtitle: 'تحليل النتائج حسب المادة الدراسية',
      navIndex: 2,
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
            // Active linked student + saved grade, bound reactively.
            Obx(() {
              final ParentChild child = controller.activeChild;
              return ParentCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.cardSpacing,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: ParentColors.royalBlue.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 20,
                        color: ParentColors.royalBlue,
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
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: ParentColors.deepNavy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            child.grade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ParentColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(() {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List<Widget>.generate(
                    controller.subjectReports.length,
                    (int index) {
                      final ParentSubjectReport report =
                          controller.subjectReports[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 0 : AppSpacing.xs,
                        ),
                        child: ParentFilterChip(
                          label: report.name,
                          selected:
                              controller.selectedSubjectIndex.value == index,
                          color: report.color,
                          dotColor: report.color,
                          onTap: () => controller.selectSubject(index),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(() {
              final ParentSubjectReport report = controller.selectedReport;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _PerformanceSummaryCard(report: report),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  const ParentSectionHeader(
                    title: 'تفاصيل المادة',
                    subtitle: 'نسبة الإنجاز في كل نوع من الأنشطة',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _BreakdownCard(
                    title: 'الدروس',
                    icon: Icons.menu_book_rounded,
                    color: ParentColors.royalBlue,
                    subtitle:
                        '${report.lessonsDone} مكتملة • '
                        '${report.lessonsRemaining} متبقية',
                    percentLabel: _percent(report.lessonProgress),
                    progress: report.lessonProgress,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _BreakdownCard(
                    title: 'الواجبات',
                    icon: Icons.assignment_turned_in_outlined,
                    color: ParentColors.warning,
                    subtitle:
                        '${report.homeworksDone} تم تسليمها • '
                        '${report.homeworksRemaining} متبقية',
                    percentLabel: _percent(report.homeworkProgress),
                    progress: report.homeworkProgress,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _BreakdownCard(
                    title: 'التحديات والاختبارات',
                    icon: Icons.quiz_outlined,
                    color: ParentColors.accentTeal,
                    subtitle:
                        '${report.quizzesDone} مكتملة • '
                        '${report.quizzesRemaining} متبقية',
                    percentLabel: _percent(report.quizProgress),
                    progress: report.quizProgress,
                  ),
                  const SizedBox(height: AppSpacing.cardSpacing),
                  _RecommendationNote(report: report),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PerformanceSummaryCard extends StatelessWidget {
  const _PerformanceSummaryCard({required this.report});

  final ParentSubjectReport report;

  @override
  Widget build(BuildContext context) {
    final int performance = report.performancePercent;
    final String rating = performance >= 85
        ? 'ممتاز'
        : performance >= 75
        ? 'جيد جداً'
        : performance >= 60
        ? 'جيد'
        : 'يحتاج دعماً';

    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      report.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$performance%',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: report.color,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'معدل الأداء العام',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ParentColors.slateText,
                      ),
                    ),
                    const Text(
                      'محسوب من الدروس والواجبات والاختبارات',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: <Widget>[
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: report.color.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.analytics_outlined,
                      size: 26,
                      color: report.color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: report.color.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      rating,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: report.color,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardSpacing),
          const Divider(color: ParentColors.border, height: 1),
          const SizedBox(height: AppSpacing.cardSpacing),
          ParentProgressBar(
            label: 'الدروس',
            valueLabel: _percent(report.lessonProgress),
            value: report.lessonProgress,
            color: ParentColors.royalBlue,
          ),
          const SizedBox(height: AppSpacing.sm),
          ParentProgressBar(
            label: 'الواجبات',
            valueLabel: _percent(report.homeworkProgress),
            value: report.homeworkProgress,
            color: ParentColors.warning,
          ),
          const SizedBox(height: AppSpacing.sm),
          ParentProgressBar(
            label: 'الاختبارات والتحديات',
            valueLabel: _percent(report.quizProgress),
            value: report.quizProgress,
            color: ParentColors.accentTeal,
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.percentLabel,
    required this.progress,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String subtitle;
  final String percentLabel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: ParentColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  percentLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ParentProgressBar(value: progress, color: color, height: 7),
        ],
      ),
    );
  }
}

class _RecommendationNote extends StatelessWidget {
  const _RecommendationNote({required this.report});

  final ParentSubjectReport report;

  @override
  Widget build(BuildContext context) {
    final bool isStrong = report.performancePercent >= 78;
    final String message = isStrong
        ? 'أداء ${report.name} متوازن. واصلي تشجيع الطفل على الحفاظ على '
              'هذا المستوى مع مراجعة قصيرة أسبوعياً.'
        : 'يحتاج ${report.name} إلى دعم إضافي. ننصح بجلسة مراجعة قصيرة '
              'لمدة 15 دقيقة ثلاث مرات أسبوعياً.';

    return ParentCard(
      backgroundColor: isStrong
          ? const Color(0xFFF0FDFA)
          : const Color(0xFFFFFBEB),
      borderColor: isStrong
          ? ParentColors.accentTeal.withValues(alpha: 0.22)
          : ParentColors.warning.withValues(alpha: 0.25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isStrong
                ? Icons.lightbulb_outline_rounded
                : Icons.support_agent_rounded,
            size: 20,
            color: isStrong ? ParentColors.accentTeal : ParentColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isStrong ? 'توصية المتابعة' : 'يحتاج إلى دعم',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isStrong
                        ? ParentColors.accentTeal
                        : const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.slateText,
                    height: 1.55,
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

String _percent(double value) => '${(value * 100).round()}%';
