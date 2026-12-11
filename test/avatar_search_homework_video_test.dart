import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/arabic_home_work/view/arabic_home_work_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons/view/lesson_video_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons_list/view/lessons_list_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons_list/view/widgets/build_search_bar.dart';
import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/list_of_homeworks_screen.dart';
import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/widget/path_node.dart';
import 'package:learn_and_rise_final_progect/features/my_profile/view/my_profile_screen.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Batch 7 verification:
///  * unified selected avatar across «حسابي» / My Profile
///  * sequential homework unlocking (math list UI)
///  * Arabic homework opens cleanly with blank seed answers
///  * live Arabic-friendly lesson search + empty state + reset
///  * in-app video: YouTube resolution/id extraction + screen rendering
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final AppProgressService service = AppProgressService.instance;

  const Subject mathSubject = Subject(
    id: 'math',
    title: 'الرياضيات',
    description: '',
    grade: 'grade_1',
    order: 2,
    isActive: true,
  );

  const Subject arabicSubject = Subject(
    id: 'arabic',
    title: 'اللغة العربية',
    description: '',
    grade: 'grade_1',
    order: 1,
    isActive: true,
  );

  String homeworkCacheJson() {
    Map<String, Object?> homework(int number, String title) {
      return <String, Object?>{
        'id': 'hw-math-$number',
        'subjectId': 'math',
        'title': title,
        'description': 'وصف الواجب $number',
        'type': 'exercise',
        'questionsCount': 3,
        'pointsReward': 50,
        'isLocked': number > 1,
        'dueAt': null,
        'imageUrl': '',
        'createdAt': null,
        'updatedAt': null,
      };
    }

    // Titles sort (ContentService sorts by title) in progression order.
    return jsonEncode(<Map<String, Object?>>[
      homework(1, '1- واجب الجمع'),
      homework(2, '2- واجب الطرح'),
      homework(3, '3- واجب الضرب'),
    ]);
  }

  String lessonsCacheJson() {
    Map<String, Object?> lesson(int number, String title, String desc) {
      return <String, Object?>{
        'id': 'lesson-$number',
        'subjectId': 'math',
        'title': title,
        'description': desc,
        'order': number,
        'durationMinutes': 5,
        'isLocked': false,
        'imageUrl': '',
        'videoUrl': 'https://youtu.be/dQw4w9WgXcQ',
        'createdAt': null,
        'updatedAt': null,
      };
    }

    return jsonEncode(<Map<String, Object?>>[
      lesson(1, 'جمع الأعداد الكبيرة', 'نتعلم الجمع'),
      lesson(2, 'طرح الأعداد', 'نتعلم الطرح'),
      lesson(3, 'مقدمة في الضرب', 'الضرب الذهني'),
    ]);
  }

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cache_homeworks_math': homeworkCacheJson(),
      'cache_lessons_math': lessonsCacheJson(),
    });
    await service.clear();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpSteps(WidgetTester tester, [int times = 10]) async {
    for (int i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpHome(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? screenUtilChild) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            home: child,
          );
        },
      ),
    );
    await tester.pump();
  }

  testWidgets('selected avatar is unified across حسابي and My Profile', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-5',
      name: 'عمر أحمد',
      code: '5555',
    );
    await service.updateSelectedAvatar('assets/images/A3.png');
    expect(service.sessionAvatar.value, 'assets/images/A3.png');

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_session_avatar'), 'assets/images/A3.png');

    await pumpHome(tester, const ProfileScreen());
    await pumpSteps(tester, 5);
    expect(find.image(const AssetImage('assets/images/A3.png')), findsWidgets);

    await pumpHome(tester, const MyProfileScreen());
    await pumpSteps(tester, 5);
    expect(find.image(const AssetImage('assets/images/A3.png')), findsWidgets);
  });

  testWidgets('math homework unlocks sequentially as each is completed', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-6',
      name: 'عمر أحمد',
      code: '6666',
    );

    await pumpHome(tester, const ListOfHomeworksScreen(subject: mathSubject));
    await pumpSteps(tester, 20);

    List<PathNode> nodes() =>
        tester.widgetList<PathNode>(find.byType(PathNode)).toList();
    expect(nodes(), hasLength(3));
    expect(nodes().map((PathNode n) => n.isLocked), <bool>[false, true, true]);
    expect(nodes().map((PathNode n) => n.isCompleted), <bool>[
      false,
      false,
      false,
    ]);

    await service.saveHomeworkProgress(
      homeworkId: 'hw-math-1',
      isCompleted: true,
      points: 50,
      subjectId: 'math',
    );
    await pumpSteps(tester, 5);
    expect(nodes().map((PathNode n) => n.isCompleted), <bool>[
      true,
      false,
      false,
    ]);
    expect(nodes().map((PathNode n) => n.isLocked), <bool>[false, false, true]);

    await service.saveHomeworkProgress(
      homeworkId: 'hw-math-2',
      isCompleted: true,
      points: 50,
      subjectId: 'math',
    );
    await pumpSteps(tester, 5);
    expect(nodes().last.isLocked, isFalse);
  });

  testWidgets('first Arabic homework opens cleanly with blank seed answers', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-8',
      name: 'عمر أحمد',
      code: '8888',
    );

    const SolveActivity activity = SolveActivity(
      id: 'arabic-hw-1',
      title: 'واجب الحروف',
      description: '',
      type: SolveActivityType.homework,
      questions: <QuizQuestion>[
        QuizQuestion(
          id: 'aq1',
          subjectId: 'arabic',
          parentId: 'arabic-hw-1',
          parentType: 'homework',
          question: 'أكمل الحرف الناقص',
          options: <String>['ق', 'ل'],
          correctAnswer: '',
          type: 'fill_blank',
        ),
      ],
      pointsReward: 40,
      starsReward: 3,
    );

    await pumpHome(
      tester,
      const ArabicHomeWorkScreen(
        args: SolveFlowArgs(subject: arabicSubject, activity: activity),
      ),
    );
    await pumpSteps(tester, 10);

    expect(tester.takeException(), isNull);
    // Fallback letter bank (ق ق ل د) is present and exercises render.
    expect(find.text('ق'), findsWidgets);
    expect(find.text('ل'), findsWidgets);
    expect(find.text('د'), findsWidgets);
  });

  testWidgets('lesson search filters live with Arabic normalization', (
    tester,
  ) async {
    await pumpHome(tester, const LessonsListScreen(subject: mathSubject));
    await pumpSteps(tester, 20);

    expect(find.text('جمع الأعداد الكبيرة'), findsOneWidget);
    expect(find.text('طرح الأعداد'), findsOneWidget);
    expect(find.text('مقدمة في الضرب'), findsOneWidget);

    // Alef-less query matches alef-hamza titles after normalization.
    await tester.enterText(find.byType(TextField), 'اعداد');
    await pumpSteps(tester, 5);
    expect(find.text('جمع الأعداد الكبيرة'), findsOneWidget);
    expect(find.text('طرح الأعداد'), findsOneWidget);
    expect(find.text('مقدمة في الضرب'), findsNothing);

    // No matches -> clean empty state with a reset action.
    await tester.enterText(find.byType(TextField), 'زززز');
    await pumpSteps(tester, 5);
    expect(find.text('لا توجد دروس مطابقة لبحثك'), findsOneWidget);

    await tester.tap(find.text('مسح البحث'));
    await pumpSteps(tester, 5);
    expect(find.text('مقدمة في الضرب'), findsOneWidget);
  });

  test('lesson video URL resolution + YouTube id extraction', () {
    const Lesson youtubeLesson = Lesson(
      id: 'lv-1',
      subjectId: 'math',
      title: 'جمع الأعداد',
      description: '',
      order: 1,
      durationMinutes: 5,
      isLocked: false,
      videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    );
    expect(
      resolveLessonVideoUrl(lesson: youtubeLesson, subject: mathSubject),
      youtubeLesson.videoUrl,
    );
    expect(
      YoutubePlayer.convertUrlToId(youtubeLesson.videoUrl!),
      'dQw4w9WgXcQ',
    );
    expect(
      YoutubePlayer.convertUrlToId('https://youtu.be/dQw4w9WgXcQ?si=xyz'),
      'dQw4w9WgXcQ',
    );
    expect(isDirectVideoUrl('https://example.com/lesson.mp4'), isTrue);
    expect(isDirectVideoUrl(youtubeLesson.videoUrl!), isFalse);
    expect(
      isDirectVideoUrl('https://www.youtube.com/results?search_query=x'),
      isFalse,
    );
    expect(normalizeLessonSearchText('أعدادٌ كبيرة'), 'اعداد كبيره');
    expect(matchesLessonQuery('اعداد', <String>['جمع الأعداد']), isTrue);
    expect(matchesLessonQuery('اعداد', <String>['مقدمة في الضرب']), isFalse);
  });

  testWidgets('direct video file degrades gracefully in tests', (tester) async {
    // The embedded YouTube WebView cannot be pumped in unit tests (no
    // InAppWebViewPlatform), so this covers the direct-file path: the
    // native player is attempted, fails without a platform implementation,
    // and the screen falls back cleanly instead of crashing.
    const Lesson lesson = Lesson(
      id: 'lv-2',
      subjectId: 'math',
      title: 'جمع الأعداد',
      description: 'شرح الجمع خطوة بخطوة',
      order: 1,
      durationMinutes: 5,
      isLocked: false,
      videoUrl: 'https://example.com/lesson.mp4',
    );

    await pumpHome(
      tester,
      const LessonVideoScreen(
        args: LessonVideoArgs(
          subject: mathSubject,
          lesson: lesson,
          videoUrl: 'https://example.com/lesson.mp4',
        ),
      ),
    );
    await pumpSteps(tester, 15);

    expect(find.text('مشاهدة الدرس'), findsOneWidget);
    expect(find.text('جمع الأعداد'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
