import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/content_service.dart';
import 'package:learn_and_rise_final_progect/features/challenges/view/challenges_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:learn_and_rise_final_progect/features/parent/models/parent_models.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for the session/offline/parent batch:
///  * returning student session reopens straight into the student home
///  * content cache serves subjects fully offline
///  * subject challenge cards show live per-subject points/stars
///  * parent screens bind to the logged-in student with derived metrics
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final AppProgressService service = AppProgressService.instance;

  const Map<String, Object> subjectsCache = <String, Object>{
    'cache_subjects_all':
        '[{"id":"science","title":"العلوم",'
        '"description":"علوم","grade":"grade_1","order":3,'
        '"isActive":true,"imageUrl":"","themeColor":null,'
        '"createdAt":null,"updatedAt":null},'
        '{"id":"math","title":"الرياضيات","description":"رياضيات",'
        '"grade":"grade_1","order":2,"isActive":true,"imageUrl":"",'
        '"themeColor":null,"createdAt":null,"updatedAt":null}]',
  };

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{...subjectsCache});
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

  Future<void> pumpApp(
    WidgetTester tester, {
    Widget? child,
    bool useRoutes = false,
  }) async {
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
            initialRoute: useRoutes ? AppRoutes.splash : null,
            getPages: useRoutes ? AppPages.routes : null,
            home: useRoutes ? null : child,
          );
        },
      ),
    );
    await tester.pump();
  }

  testWidgets('returning student session goes straight to student home', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-9',
      name: 'ليان خالد',
      code: '9999',
      level: 'grade_3',
    );
    expect(service.hasRealStudentSession, isTrue);

    await pumpApp(tester, useRoutes: true);
    // Splash stays visible for 6 seconds before routing.
    await tester.pump(const Duration(seconds: 10));
    await pumpSteps(tester, 15);

    expect(Get.currentRoute, AppRoutes.homeShell);
    expect(find.textContaining('أهلاً بك يا بطل'), findsWidgets);
    expect(find.textContaining('أهلاً بك في عالم التعلم والمرح'), findsNothing);
  });

  testWidgets('content cache serves subjects fully offline', (tester) async {
    // No Firebase app in tests: the Firestore fetch fails immediately and
    // the SharedPreferences cache must answer instead of throwing.
    final List<Subject> subjects = await ContentService().getSubjects();
    expect(subjects, hasLength(2));
    // Sorted by the subjects' `order` field (math=2 before science=3).
    expect(subjects.map((Subject s) => s.title), <String>[
      'الرياضيات',
      'العلوم',
    ]);
  });

  testWidgets('subject challenge cards react to earned points/stars', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-3',
      name: 'عمر أحمد',
      code: '1111',
    );

    // Complete a science challenge: +50 points, 5 stars (perfect score).
    await service.submitActivity(
      subjectId: 'science',
      activity: SolveActivity(
        id: 'science-challenge-1',
        title: 'تحدي العلوم',
        description: '',
        type: SolveActivityType.challenge,
        questions: const <QuizQuestion>[
          QuizQuestion(
            id: 'sq1',
            subjectId: 'science',
            parentId: 'science-challenge-1',
            parentType: 'challenge',
            question: 'سؤال',
            options: <String>['صح'],
            correctAnswer: 'صح',
            type: 'multiple_choice',
          ),
        ],
        pointsReward: 50,
        starsReward: 5,
      ),
      selectedAnswers: const <String?>['صح'],
    );

    expect(service.earnedPointsForSubject('science'), 50);
    expect(service.earnedStarsForSubject('science'), 5);

    await pumpApp(tester, child: const ChallengesScreen());
    await pumpSteps(tester, 20);

    expect(find.text('تحديات العلوم'), findsOneWidget);
    expect(find.text('50 نقطة'), findsOneWidget);
    expect(service.totalPoints.value, 50);
  });

  testWidgets('parent screens bind to the logged-in student', (tester) async {
    await service.establishStudentSession(
      studentId: 'student-7',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_3',
    );
    await service.completeLesson(subjectId: 'science', lessonId: 'science_1');
    await service.submitActivity(
      subjectId: 'math',
      activity: SolveActivity(
        id: 'math-challenge-1',
        title: 'تحدي الرياضيات',
        description: '',
        type: SolveActivityType.challenge,
        questions: const <QuizQuestion>[
          QuizQuestion(
            id: 'mq1',
            subjectId: 'math',
            parentId: 'math-challenge-1',
            parentType: 'challenge',
            question: 'سؤال',
            options: <String>['٥'],
            correctAnswer: '٥',
            type: 'multiple_choice',
          ),
        ],
        pointsReward: 80,
        starsReward: 4,
      ),
      selectedAnswers: const <String?>['٥'],
    );

    await pumpApp(tester, child: const SizedBox.shrink());
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);

    // Active child is the logged-in student — no demo names.
    expect(controller.activeChild.name, 'ليان خالد');
    expect(controller.activeChild.grade, contains('الثالث'));
    expect(controller.activeChild.loginCode, '7788');
    expect(
      controller.children.map((child) => child.name),
      isNot(contains('يوسف أحمد')),
    );
    expect(controller.children, hasLength(1));

    // Metrics derived from real recorded activity.
    expect(controller.activeChild.streakDays, greaterThanOrEqualTo(1));
    expect(controller.weeklyActivityValues.any((double v) => v > 0), isTrue);

    final dynamic mathReport = controller.subjectReports.firstWhere(
      (report) => report.name.contains('رياضيات'),
    );
    expect(mathReport.quizzesDone, greaterThanOrEqualTo(1));
    expect(mathReport.performancePercent, greaterThan(0));

    expect(controller.progressSnapshot.streakDays, greaterThanOrEqualTo(1));
    expect(controller.badges, hasLength(4));

    // Clearing the session flips the parent view to the clean zero state.
    await service.clear();
    await pumpSteps(tester, 5);
    expect(controller.activeChild.name, 'لا يوجد طالب مرتبط بعد');
    expect(controller.activeChild.overallCompletion, 0);
  });

  testWidgets('parent settings and tasks persist locally', (tester) async {
    await pumpApp(tester, child: const SizedBox.shrink());
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);

    controller.setScreenTimeLimit(90);
    controller.setBedtimeLock(false);
    controller.addTask(
      title: 'مهمة محفوظة للاختبار',
      subject: 'الرياضيات',
      dayIndex: 1,
      timeLabel: '05:00 م',
      kind: ParentTaskKind.homework,
    );
    await pumpSteps(tester, 5);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('parent_screen_time_limit'), 90);
    expect(prefs.getBool('parent_bedtime_lock'), isFalse);
    final String? tasksRaw = prefs.getString('parent_tasks');
    expect(tasksRaw, isNotNull);
    expect(tasksRaw, contains('مهمة محفوظة للاختبار'));
    expect(jsonDecode(tasksRaw!), isA<List<dynamic>>());

    // Flush the add-task confirmation snackbar (timer + animation).
    await pumpSteps(tester, 40);
  });
}
