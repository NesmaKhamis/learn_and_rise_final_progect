import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/entrance_animation.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';
import '../../lessons/view/lesson_video_screen.dart';

class LessonsListScreen extends StatefulWidget {
  const LessonsListScreen({super.key, required this.subject});

  final Subject subject;

  @override
  State<LessonsListScreen> createState() => _LessonsListScreenState();
}

class _LessonsListScreenState extends State<LessonsListScreen> {
  late final Future<List<Lesson>> _lessonsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  /// Grade whose lessons to show: the subject's own grade when it carries
  /// one, otherwise the student's saved grade.
  String? get _effectiveGrade =>
      StudentGrade.normalizeGradeId(widget.subject.grade) ??
      AppProgressService.instance.savedGradeId;

  @override
  void initState() {
    super.initState();
    _lessonsFuture = ContentService().getLessons(
      widget.subject.id,
      grade: _effectiveGrade,
    );
    AppProgressService.instance.initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  Widget _buildSearchEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.search_off_rounded,
            size: 48,
            color: ChildColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد دروس مطابقة لبحثك',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'جرّب كلمة أخرى أو امسح البحث لعرض كل الدروس.',
            style: TextStyle(fontSize: 12.sp, color: ChildColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: _clearSearch,
            icon: const Icon(Icons.clear_rounded),
            label: const Text('مسح البحث'),
          ),
        ],
      ),
    );
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Get.back();
    } else {
      Get.offNamed(
        AppRoutes.subjectModule,
        arguments: SubjectRouteArgs(subject: widget.subject),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              CustomAppBar(
                title: 'قائمة الدروس',
                onBackPressed: _goBack,
                actions: const <Widget>[],
              ),
              const SizedBox(height: AppSpacing.cardSpacing),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: buildSearchBar(
                  controller: _searchController,
                  onChanged: (String value) =>
                      setState(() => _searchQuery = value),
                  showClear: _searchQuery.isNotEmpty,
                  onClear: _clearSearch,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: FutureBuilder<List<Lesson>>(
                  future: _lessonsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<Lesson> lessons =
                        snapshot.data ?? const <Lesson>[];
                    final int extraLesson = (widget.subject.id == 'arabic')
                        ? 1
                        : 0;
                    final int totalCount = lessons.length + extraLesson;

                    // Live Arabic-friendly filtering over title + description.
                    final List<Lesson> visibleLessons =
                        _searchQuery.trim().isEmpty
                        ? lessons
                        : lessons
                              .where(
                                (Lesson lesson) => matchesLessonQuery(
                                  _searchQuery,
                                  <String>[lesson.title, lesson.description],
                                ),
                              )
                              .toList();

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.xs,
                        AppSpacing.screenPadding,
                        AppSpacing.sectionSpacing,
                      ),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Real progress: recount completed lessons whenever
                        // the shared progress snapshot changes.
                        ValueListenableBuilder<AppProgressSnapshot>(
                          valueListenable: AppProgressService.instance.progress,
                          builder:
                              (
                                BuildContext context,
                                AppProgressSnapshot snapshot,
                                Widget? child,
                              ) {
                                final int completed = lessons
                                    .where(
                                      (Lesson lesson) => snapshot
                                          .completedLessonIds
                                          .contains(lesson.id),
                                    )
                                    .length;
                                return ProgressCard(
                                  subject: widget.subject,
                                  totalLessons: totalCount,
                                  completedLessons: completed,
                                );
                              },
                        ),
                        const SizedBox(height: AppSpacing.cardSpacing),
                        buildSectionHeader(totalLessons: totalCount),
                        const SizedBox(height: AppSpacing.sm),
                        if (visibleLessons.isEmpty &&
                            lessons.isNotEmpty &&
                            _searchQuery.trim().isNotEmpty)
                          _buildSearchEmptyState()
                        else
                          ...visibleLessons.asMap().entries.map((entry) {
                            final Lesson lesson = entry.value;
                            return EntranceAnimation(
                              index: entry.key,
                              child: LessonCard(
                                title: lesson.title,
                                description: lesson.description,
                                imagePath:
                                    (lesson.imageUrl?.isNotEmpty ?? false)
                                    ? lesson.imageUrl!
                                    : AppImagesConstants.addMath,
                                videoUrl: lesson.videoUrl,
                                onTap: () {
                                  Get.toNamed(
                                    AppRoutes.lessonDetail,
                                    arguments: LessonRouteArgs(
                                      subject: widget.subject,
                                      lesson: lesson,
                                    ),
                                  );
                                },
                                onWatchTap: () {
                                  Get.toNamed(
                                    AppRoutes.lessonVideo,
                                    arguments: LessonVideoArgs(
                                      subject: widget.subject,
                                      lesson: lesson,
                                      videoUrl: resolveLessonVideoUrl(
                                        lesson: lesson,
                                        subject: widget.subject,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                      ],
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
}
