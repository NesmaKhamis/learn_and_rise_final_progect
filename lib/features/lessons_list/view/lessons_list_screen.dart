import 'package:url_launcher/url_launcher.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';

class LessonsListScreen extends StatefulWidget {
  const LessonsListScreen({
    super.key,
    required this.subject,
  });

  final Subject subject;

  @override
  State<LessonsListScreen> createState() => _LessonsListScreenState();
}

class _LessonsListScreenState extends State<LessonsListScreen> {
  late final Future<List<Lesson>> _lessonsFuture;

  @override
  void initState() {
    super.initState();
    _lessonsFuture = ContentService().getLessons(widget.subject.id);
    AppProgressService.instance.initialize();
  }

  Future<void> _launchYoutube() async {
    final Uri url = Uri.parse('https://www.youtube.com/watch?v=LyzupN62MGA');
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ghostWhite,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              AppSizes.h16,
              CustomAppBar(
                title: 'قائمة الدروس',
                onBackPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.subjectModule,
                        (route) => false,
                    arguments: SubjectRouteArgs(subject: widget.subject),
                  );
                },
                actions: const <Widget>[],
              ),
              AppSizes.h20,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: buildSearchBar(),
              ),
              AppSizes.h10,
              Expanded(
                child: FutureBuilder<List<Lesson>>(
                  future: _lessonsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<Lesson> lessons = snapshot.data ?? const <Lesson>[];

                    final int extraLesson = (widget.subject.id == 'arabic') ? 1 : 0;
                    final int totalCount = lessons.length + extraLesson;

                    return ListView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        AppSizes.h20,
                        ProgressCard(
                          subject: widget.subject,
                          totalLessons: totalCount,
                        ),
                        AppSizes.h20,
                        buildSectionHeader(totalLessons: totalCount),
                        AppSizes.h16,

                        ...lessons.map((lesson) {
                          return LessonCard(
                            title: lesson.title,
                            description: lesson.description,
                            imagePath: lesson.imageUrl ?? AppImagesConstants.addMath,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.lessonDetail,
                                arguments: LessonRouteArgs(
                                  subject: widget.subject,
                                  lesson: lesson,
                                ),
                              );
                            },
                          );
                        }),


                        AppSizes.h20,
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