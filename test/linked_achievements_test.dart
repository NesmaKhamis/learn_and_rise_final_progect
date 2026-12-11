import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/achievements/model/level_badges.dart';
import 'package:learn_and_rise_final_progect/features/achievements/view/achievements_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Batch verification:
///  (a) student logout -> parent flow keeps the linked student + progress
///  (b) «إنجازاتي» shows level + locked/unlocked badges with remaining
///      requirements and reacts live to earned points
///  (c) student actions reflect immediately in parent metrics
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final AppProgressService service = AppProgressService.instance;

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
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

  Future<void> earnMathChallenge() async {
    await service.submitActivity(
      subjectId: 'math',
      activity: const SolveActivity(
        id: 'math-link-1',
        title: 'تحدي الرياضيات',
        description: '',
        type: SolveActivityType.challenge,
        questions: <QuizQuestion>[
          QuizQuestion(
            id: 'mq1',
            subjectId: 'math',
            parentId: 'math-link-1',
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
  }

  testWidgets('logout keeps linked student in parent screens', (tester) async {
    await service.establishStudentSession(
      studentId: 'student-7',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_3',
      avatarPath: 'assets/images/A2.png',
    );
    await service.completeLesson(subjectId: 'science', lessonId: 'science_1');
    await earnMathChallenge();
    expect(service.totalPoints.value, 100);

    // Student logs out…
    await service.signOutSession();
    expect(service.hasStudentSession.value, isFalse);
    // …but the linked record + progress survive for the Parent flow.
    expect(service.linkedStudentId, 'student-7');
    expect(service.linkedStudentName, 'ليان خالد');
    expect(service.totalPoints.value, 100);

    await pumpHome(tester, const SizedBox.shrink());
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 15);

    expect(controller.activeChild.id, 'student-7');
    expect(controller.activeChild.name, 'ليان خالد');
    expect(controller.activeChild.grade, contains('الثالث'));
    expect(controller.activeChild.loginCode, '7788');
    expect(controller.activeChild.streakDays, greaterThanOrEqualTo(1));
    expect(controller.activeChild.dailyMinutes, greaterThan(0));

    // Switching to a different student updates the parent context cleanly
    // without carrying the previous student's points over.
    await service.establishStudentSession(
      studentId: 'student-8',
      name: 'عمر جديد',
      code: '0001',
      level: 'grade_1',
    );
    await pumpSteps(tester, 10);
    expect(controller.activeChild.name, 'عمر جديد');
    expect(service.totalPoints.value, 0);
  });

  testWidgets('student actions reflect immediately in parent metrics', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-11',
      name: 'سارة أحمد',
      code: '1111',
    );

    await pumpHome(tester, const SizedBox.shrink());
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);

    expect(controller.activeChild.dailyMinutes, 0);
    final int revisionBefore = controller.metricsRevision.value;

    await service.completeLesson(subjectId: 'math', lessonId: 'math_lesson_1');
    await pumpSteps(tester, 10);

    expect(controller.metricsRevision.value, greaterThan(revisionBefore));
    expect(controller.activeChild.dailyMinutes, greaterThanOrEqualTo(5));
    expect(controller.activeChild.streakDays, greaterThanOrEqualTo(1));
    expect(controller.weeklyActivityValues.any((double v) => v > 0), isTrue);
  });

  test('level thresholds compute progress correctly', () {
    final LevelProgressInfo atZero = levelForPoints(0);
    expect(atZero.level.index, 0);
    expect(atZero.progressToNext, 0);
    expect(atZero.pointsToNextLevel, 100);

    final LevelProgressInfo at150 = levelForPoints(150);
    expect(at150.level.index, 1);
    expect(at150.progressToNext, closeTo(0.25, 0.001));
    expect(at150.pointsToNextLevel, 150);
    expect(at150.nextLevel?.index, 2);

    final LevelProgressInfo maxed = levelForPoints(5000);
    expect(maxed.level.index, achievementsLevels.length - 1);
    expect(maxed.progressToNext, 1);
    expect(maxed.nextLevel, isNull);
  });

  testWidgets('achievements screen: level, badges, remaining, reactivity', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-12',
      name: 'عمر أحمد',
      code: '1212',
    );
    await service.completeLesson(subjectId: 'math', lessonId: 'math_lesson_9');

    await pumpHome(tester, const AchievementsScreen());
    await pumpSteps(tester, 10);

    // Level card at 20 points: first level, 80 points remaining.
    expect(find.text('المستوى الأول'), findsOneWidget);
    expect(find.textContaining('تبقّى 80 نقطة'), findsWidgets);

    // First-lesson badge unlocked; points-100 badge still locked.
    expect(find.text('أول خطوة'), findsOneWidget);
    expect(find.text('نجم صاعد'), findsOneWidget);
    expect(find.text('مفتوح'), findsOneWidget);
    expect(find.text('إنجازاتي'), findsWidgets);

    // Earn 80 more points -> level up + badge unlocks, reactively.
    await earnMathChallenge();
    await pumpSteps(tester, 10);

    expect(find.text('المستوى الثاني'), findsOneWidget);
    expect(find.text('مفتوح'), findsNWidgets(2));
    expect(service.totalPoints.value, 100);
  });
}
