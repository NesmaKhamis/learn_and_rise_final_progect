import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';
import 'widget/path_node.dart';

class ListOfHomeworksScreen extends StatelessWidget {
  const ListOfHomeworksScreen({super.key, required this.subject});
  final Subject subject;

  /// Grade whose homeworks to show: the subject's own grade when present,
  /// otherwise the student's saved grade.
  String? get _effectiveGrade =>
      StudentGrade.normalizeGradeId(subject.grade) ??
      AppProgressService.instance.savedGradeId;

  static const double _verticalSpacing = 190.0;
  static const double _nodeSize = 95.0;

  Color get _accentColor {
    switch (subject.id.toLowerCase()) {
      case 'arabic':
        return ChildColors.arabic;
      case 'math':
        return ChildColors.math;
      case 'science':
        return ChildColors.science;
      case 'english':
        return ChildColors.english;
      default:
        return ChildColors.primaryOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              CustomAppBar(
                title: 'مسار الواجبات',
                onBackPressed: () => Get.back(),
              ),
              Expanded(
                child: FutureBuilder<List<Homework>>(
                  future: ContentService().getHomeworks(
                    subject.id,
                    grade: _effectiveGrade,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return Center(
                        child: CircularProgressIndicator(color: _accentColor),
                      );
                    }

                    final List<Homework> homeworks =
                        snapshot.data ?? const <Homework>[];
                    if (homeworks.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ValueListenableBuilder<AppProgressSnapshot>(
                      valueListenable: AppProgressService.instance.progress,
                      builder: (context, progress, _) {
                        return _buildPath(context, homeworks);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Path
  // ---------------------------------------------------------------------------

  Widget _buildPath(BuildContext context, List<Homework> homeworks) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double totalHeight = homeworks.length * _verticalSpacing + 150;

        final List<double> nodeBottoms = List<double>.generate(
          homeworks.length,
          (int index) => index * _verticalSpacing + 60,
        );

        final List<Offset> nodeCenters = List<Offset>.generate(
          homeworks.length,
          (int index) {
            final double left = _nodeLeft(index, width);
            final double centerY =
                totalHeight - nodeBottoms[index] - _nodeSize / 2;
            return Offset(left + _nodeSize / 2, centerY);
          },
        );

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: SizedBox(
            width: width,
            height: totalHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: PathPainter(
                      centers: nodeCenters,
                      color: _accentColor,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: buildDecorations(
                      width: width,
                      nodeCenters: nodeCenters,
                    ),
                  ),
                ),
                for (int i = 0; i < homeworks.length; i++)
                  _buildNode(i, homeworks, width, nodeBottoms[i]),
                for (int i = 0; i < homeworks.length; i++)
                  _buildStageLabel(i, homeworks, width, nodeBottoms[i]),
              ],
            ),
          ),
        );
      },
    );
  }

  double _nodeLeft(int index, double width) {
    return index.isEven ? width * 0.62 : width * 0.18;
  }

  Widget _buildNode(
    int index,
    List<Homework> homeworks,
    double width,
    double bottom,
  ) {
    final Homework homework = homeworks[index];
    final bool isCompleted = AppProgressService.instance.isHomeworkCompleted(
      homework.id,
    );
    final bool isLocked =
        index > 0 &&
        !AppProgressService.instance.isHomeworkCompleted(
          homeworks[index - 1].id,
        );
    final bool isActive = !isLocked && !isCompleted;

    return Positioned(
      bottom: bottom,
      left: _nodeLeft(index, width),
      child: GestureDetector(
        onTap: () => _openHomework(homework, index, isLocked),
        child: PathNode(
          label: toArabic('${index + 1}'),
          isLocked: isLocked,
          isCompleted: isCompleted,
          color: isLocked
              ? AppColors.gray7
              : (isCompleted ? AppColors.green5 : _accentColor),
          ringColor: isLocked
              ? AppColors.gray6
              : (isCompleted
                    ? AppColors.green6
                    : _accentColor.withValues(alpha: 0.45)),
          isActive: isActive,
        ),
      ),
    );
  }

  Widget _buildStageLabel(
    int index,
    List<Homework> homeworks,
    double width,
    double bottom,
  ) {
    final Homework homework = homeworks[index];
    final bool isCompleted = AppProgressService.instance.isHomeworkCompleted(
      homework.id,
    );
    final bool isLocked =
        index > 0 &&
        !AppProgressService.instance.isHomeworkCompleted(
          homeworks[index - 1].id,
        );
    final bool nodeOnRight = index.isEven;

    return Positioned(
      left: nodeOnRight ? width * 0.02 : width * 0.54,
      bottom: bottom + 10,
      width: width * 0.44,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: ChildColors.cardWhite,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(
            color: isLocked
                ? ChildColors.divider
                : _accentColor.withValues(alpha: 0.18),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _accentColor.withValues(alpha: isLocked ? 0.05 : 0.12),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    'المرحلة ${toArabic('${index + 1}')}',
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      color: _accentColor,
                    ),
                  ),
                ),
                if (isLocked || isCompleted) ...[
                  const SizedBox(width: 4),
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.lock_rounded,
                    size: 13.sp,
                    color: isCompleted
                        ? AppColors.green5
                        : ChildColors.textMuted,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 5),
            Text(
              homework.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                color: ChildColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              homework.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.sp,
                height: 1.35,
                color: ChildColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.route_outlined,
              size: 64.sp,
              color: ChildColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.cardSpacing),
            Text(
              'لا توجد واجبات لهذه المادة بعد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: ChildColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'عد قريباً، فالمزيد من المراحل في الطريق!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: ChildColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _openHomework(
    Homework homework,
    int index,
    bool isLocked,
  ) async {
    if (isLocked) {
      Get.snackbar(
        'المرحلة مقفلة',
        'أكمل المرحلة السابقة أولاً لتفتح هذه المرحلة.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final int stageNumber = index + 1;

    // The second Arabic stage has a dedicated word-building challenge.
    // Only mark the stage complete when the child actually finished it
    // (backing out must not unlock the next stage for free).
    if (subject.id == 'arabic' && stageNumber == 2) {
      await Get.toNamed(AppRoutes.wordChallenge);
      if (AppProgressService.instance.isHomeworkCompleted('word_challenge_1')) {
        await AppProgressService.instance.saveHomeworkProgress(
          homeworkId: homework.id,
          isCompleted: true,
          subjectId: subject.id,
        );
      }
      return;
    }

    try {
      final activity = await ContentService().getHomeworkActivity(homework);
      final String route;
      if (subject.id == 'math') {
        route = AppRoutes.mathHomework;
      } else if (subject.id == 'arabic') {
        route = AppRoutes.arabicHomework;
      } else {
        route = AppRoutes.solveHomework;
      }

      await Get.toNamed(
        route,
        arguments: SolveFlowArgs(subject: subject, activity: activity),
      );
    } catch (error) {
      Get.snackbar(
        'تعذّر فتح الواجب',
        'حاول مرة أخرى بعد قليل.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
