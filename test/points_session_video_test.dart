import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/home/view/widgets/subject_card.dart';
import 'package:learn_and_rise_final_progect/features/lessons/view/lesson_video_screen.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';
import 'package:learn_and_rise_final_progect/features/student_login/view/student_login_screen.dart';
import 'package:learn_and_rise_final_progect/features/user_selection/view/user_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for Batch 6:
///  * real reactive points/stars (award once, best-score rule, persisted)
///  * student session persistence recognized by «حسابي»
///  * in-app lesson video screen (fallback player + mark completed)
///  * subject card without the completed/total badge
///  * dashboard card order: إنجاز اليوم before ابدأ رحلتك التعليمية
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final AppProgressService service = AppProgressService.instance;

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await service.clear();
  });

  Future<void> pumpSteps(WidgetTester tester, [int times = 10]) async {
    for (int i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpHome(
    WidgetTester tester,
    Widget child, {
    bool dashboardSize = true,
  }) async {
    if (dashboardSize) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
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

  const Subject mathSubject = Subject(
    id: 'math',
    title: 'الرياضيات',
    description: '',
    grade: '',
    order: 2,
    isActive: true,
  );

  QuizQuestion quizQuestion(String id, String correct) {
    return QuizQuestion(
      id: id,
      subjectId: 'math',
      parentId: 'challenge-1',
      parentType: 'challenge',
      question: 'سؤال',
      options: <String>['أ', correct],
      correctAnswer: correct,
      type: 'multiple_choice',
    );
  }

  testWidgets('points & stars: award once, best-score rule, persisted', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-1',
      name: 'سارة أحمد',
      code: '4321',
    );
    expect(service.hasStudentSession.value, isTrue);
    expect(service.effectiveUserId, 'student-1');
    expect(service.sessionStudentName, 'سارة أحمد');

    final SolveActivity activity = SolveActivity(
      id: 'challenge-1',
      title: 'تحدي الجمع',
      description: '',
      type: SolveActivityType.challenge,
      questions: <QuizQuestion>[
        quizQuestion('q1', '٥'),
        quizQuestion('q2', '٧'),
      ],
      pointsReward: 100,
      starsReward: 5,
    );

    final SolveResult first = await service.submitActivity(
      subjectId: 'math',
      activity: activity,
      selectedAnswers: const <String?>['٥', '٧'],
    );
    expect(first.earnedPoints, 100);
    expect(first.earnedStars, 5);
    expect(service.totalPoints.value, 100);
    expect(service.totalStars.value, 5);
    expect(service.progress.value.totalPoints, 100);

    // Replay with a worse score: totals must not double-count or drop.
    final SolveResult replay = await service.submitActivity(
      subjectId: 'math',
      activity: activity,
      selectedAnswers: const <String?>['٥', null],
    );
    expect(replay.earnedPoints, 100);
    expect(service.totalPoints.value, 100);
    expect(service.totalStars.value, 5);

    // Lesson completion awards +20 points / +2 stars exactly once.
    await service.completeLesson(subjectId: 'math', lessonId: 'lesson-a');
    expect(service.isLessonCompleted('lesson-a'), isTrue);
    expect(service.totalPoints.value, 120);
    expect(service.totalStars.value, 7);

    await service.completeLesson(subjectId: 'math', lessonId: 'lesson-a');
    expect(service.totalPoints.value, 120);
    expect(service.totalStars.value, 7);

    // Survives a re-initialize (local persistence) with the session intact.
    await service.initialize();
    expect(service.totalPoints.value, 120);
    expect(service.sessionStudentId, 'student-1');
    expect(service.sessionStudentCode, '4321');

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_session_id'), 'student-1');
  });

  testWidgets('حسابي recognizes the student session and live points', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-2',
      name: 'سارة أحمد',
      code: '1234',
    );
    await service.completeLesson(subjectId: 'math', lessonId: 'lesson-p1');

    await pumpHome(tester, const ProfileScreen());
    await pumpSteps(tester, 5);

    expect(find.text('لم يتم تسجيل الدخول بعد'), findsNothing);
    expect(find.textContaining('سارة أحمد'), findsWidgets);
    expect(find.textContaining('20 نقطة'), findsWidgets);
    expect(find.textContaining('2 نجمة'), findsWidgets);
  });

  testWidgets('guest login is gone from selection and login screens', (
    tester,
  ) async {
    await pumpHome(tester, const UserSelectionScreen());
    await pumpSteps(tester, 5);

    expect(find.text('الدخول كضيف'), findsNothing);
    expect(find.textContaining('ضيف'), findsNothing);
    expect(find.text('طالب/ة'), findsOneWidget);
    expect(find.text('ولي أمر'), findsOneWidget);

    await pumpHome(tester, const StudentLoginScreen());
    await pumpSteps(tester, 5);

    expect(find.textContaining('زائر'), findsNothing);
    expect(find.textContaining('ضيف'), findsNothing);
    expect(find.text('هيا بنا!'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('lesson video fallback player marks lesson completed', (
    tester,
  ) async {
    const Lesson lesson = Lesson(
      id: 'lesson-video-1',
      subjectId: 'math',
      title: 'جمع الأعداد',
      description: 'نتعلم الجمع خطوة بخطوة.',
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
    await pumpSteps(tester, 5);

    expect(find.text('مشاهدة الدرس'), findsOneWidget);
    expect(
      find.textContaining('هذا الدرس متاح عبر رابط فيديو خارجي'),
      findsOneWidget,
    );
    expect(find.text('فتح الفيديو'), findsOneWidget);

    await tester.tap(find.textContaining('أنجزت الدرس واكسب'));
    await pumpSteps(tester, 10);

    expect(service.isLessonCompleted('lesson-video-1'), isTrue);
    expect(
      service.totalPoints.value,
      AppProgressService.lessonCompletionPoints,
    );
    expect(find.textContaining('تم إنجاز الدرس'), findsOneWidget);

    // Flush the confirmation snackbar timer/animation.
    await pumpSteps(tester, 40);
  });

  testWidgets('subject card shows no completed/total badge', (tester) async {
    await pumpHome(
      tester,
      Scaffold(
        body: SubjectCard(
          title: 'مملكة الأرقام',
          subtitle: 'الجمع والطرح ومغامرات الأرقام',
          imagePath: 'assets/images/1.png',
          accentColor: ChildColors.math,
          pastelColor: ChildColors.mathPastel,
          completedLessons: 0,
          totalLessons: 12,
          onTap: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('مملكة الأرقام'), findsOneWidget);
    expect(find.text('0/12 دروس'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('dashboard order: إنجاز اليوم above ابدأ رحلتك التعليمية', (
    tester,
  ) async {
    await pumpHome(tester, const DashboardScreen());
    await pumpSteps(tester, 5);

    final Offset dailyTop = tester.getTopLeft(find.text('إنجاز اليوم').first);
    final Offset heroTop = tester.getTopLeft(
      find.text('ابدأ رحلتك التعليمية').first,
    );

    expect(dailyTop.dy, lessThan(heroTop.dy));
  });
}
