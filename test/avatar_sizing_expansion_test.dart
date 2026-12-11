import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/widgets/student_avatar.dart';
import 'package:learn_and_rise_final_progect/core/widgets/welcome_banner_fixed.dart';
import 'package:learn_and_rise_final_progect/data/curriculum/grade_curriculum.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/content_service.dart';
import 'package:learn_and_rise_final_progect/features/achievements/view/achievements_screen.dart';
import 'package:learn_and_rise_final_progect/features/challenges/view/challenges_screen.dart';
import 'package:learn_and_rise_final_progect/features/challenges/view/widgets/challenge_card.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/drawing_hub_screen/drawing_hub_screen.dart';
import 'package:learn_and_rise_final_progect/features/my_drawings_screen/my_drawings_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for the avatar/sizing/content-expansion polish:
///
///  * the selected character avatar is reactive in «إنجازاتي» (and on
///    Home/Parent) with a clean icon fallback when none is selected
///  * Challenges + drawing screens render balanced with no overflow
///  * Grade 1 Science/English gained homeworks/challenges/general
///    questions; Grade 2 expanded across all subjects — every list ≤ 8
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

  Subject subjectFor(String id, String grade, String title) => Subject(
    id: id,
    title: title,
    description: '',
    grade: grade,
    order: 1,
    isActive: true,
  );

  // ---------------------------------------------------------------------------
  // 1. Selected character avatar — Achievements & everywhere
  // ---------------------------------------------------------------------------

  testWidgets('Achievements shows the selected avatar reactively', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-avatar',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_2',
      avatarPath: 'assets/images/A4.png',
    );

    await pumpHome(tester, const AchievementsScreen());
    await pumpSteps(tester, 10);

    expect(find.byType(StudentAvatar), findsWidgets);
    expect(find.image(const AssetImage('assets/images/A4.png')), findsWidgets);

    // Reselecting the character updates Achievements immediately.
    await service.updateSelectedAvatar('assets/images/A2.png');
    await pumpSteps(tester, 5);
    expect(find.image(const AssetImage('assets/images/A2.png')), findsWidgets);
    expect(find.image(const AssetImage('assets/images/A4.png')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Achievements falls back cleanly when no character chosen', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-noavatar',
      name: 'عمر أحمد',
      code: '1111',
      level: 'grade_1',
    );
    expect(service.sessionAvatar.value, '');

    await pumpHome(tester, const AchievementsScreen());
    await pumpSteps(tester, 10);

    // Clean face-icon fallback — no hard-coded unrelated character image.
    expect(find.byType(StudentAvatar), findsWidgets);
    expect(find.byIcon(Icons.face_rounded), findsWidgets);
    expect(
      find.image(const AssetImage('assets/images/avatar.png')),
      findsNothing,
    );
    expect(find.image(const AssetImage('assets/images/A1.png')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected avatar is consistent on Home and Parent', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-parent-avatar',
      name: 'سارة أحمد',
      code: '2222',
      level: 'grade_3',
      avatarPath: 'assets/images/A5.png',
    );

    await pumpHome(tester, const DashboardScreen());
    await pumpSteps(tester, 10);
    expect(find.image(const AssetImage('assets/images/A5.png')), findsWidgets);

    // Parent controller binds the linked student's avatar + grade.
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);
    expect(controller.activeChild.avatarPath, 'assets/images/A5.png');
    expect(controller.activeChild.grade, contains('الثالث'));

    await pumpHome(tester, const ParentDashboardScreen());
    await pumpSteps(tester, 10);
    expect(find.image(const AssetImage('assets/images/A5.png')), findsWidgets);

    // Changing the character flows through to the Parent view too.
    await service.updateSelectedAvatar('assets/images/A6.png');
    await pumpSteps(tester, 10);
    expect(controller.activeChild.avatarPath, 'assets/images/A6.png');
    expect(find.image(const AssetImage('assets/images/A6.png')), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // 2. Balanced sizing — Challenges & drawings render without overflow
  // ---------------------------------------------------------------------------

  testWidgets('challenges subject list renders balanced cards', (tester) async {
    await service.establishStudentSession(
      studentId: 'student-challenges',
      name: 'عمر أحمد',
      code: '3333',
      level: 'grade_2',
    );

    await pumpHome(tester, const ChallengesScreen());
    await pumpSteps(tester, 20);

    expect(find.text('تحديات الرياضيات'), findsOneWidget);
    expect(find.byType(ChallengeCard), findsNWidgets(4));

    // Compact banner + reduced star/action sizing are applied.
    final WelcomeBannerFixed banner = tester.widget<WelcomeBannerFixed>(
      find.byType(WelcomeBannerFixed),
    );
    expect(banner.compact, isTrue);
    expect(banner.imageSize, lessThanOrEqualTo(112));
    final Icon star = tester
        .widgetList<Icon>(
          find.byWidgetPredicate(
            (Widget w) => w is Icon && w.icon == Icons.star_rounded,
          ),
        )
        .first;
    expect(star.size, lessThanOrEqualTo(20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('challenges detail list renders expanded grade content', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-challenges-2',
      name: 'ليان خالد',
      code: '4444',
      level: 'grade_2',
    );

    await pumpHome(
      tester,
      ChallengesScreen(subject: subjectFor('math', 'grade_2', 'الرياضيات')),
    );
    await pumpSteps(tester, 20);

    expect(find.byType(ChallengeCard), findsWidgets);
    expect(find.text('تحدي أبطال المئة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawing hub and gallery render balanced, no overflow', (
    tester,
  ) async {
    await pumpHome(tester, const DrawingHubScreen());
    await pumpSteps(tester, 15);
    expect(find.text('ارسم ولون'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await service.establishStudentSession(
      studentId: 'student-artist',
      name: 'عمر فنان',
      code: '5555',
      level: 'grade_1',
    );
    await pumpHome(tester, const MyDrawingsScreen());
    await pumpSteps(tester, 15);
    // Offline/no-Firestore gallery shows its clean empty state.
    expect(find.text('ابدأ برسم أول لوحة لك!'), findsOneWidget);
    expect(find.text('ابدأ الرسم الآن'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // 3+4. Content expansion — Grade 1 Science/English, Grade 2 all subjects
  // ---------------------------------------------------------------------------

  test('Grade 1 Science & English expanded (homeworks/challenges/quiz)', () {
    for (final String subjectId in <String>['science', 'english']) {
      final List<Homework> homeworks = GradeCurriculum.homeworksForGrade(
        subjectId,
        'grade_1',
      );
      final List<Challenge> challenges = GradeCurriculum.challengesForGrade(
        subjectId,
        'grade_1',
      );
      final List<QuizQuestion> quiz = GradeCurriculum.quizQuestionsFor(
        subjectId,
        'grade_1',
      );

      expect(homeworks.length, greaterThan(2), reason: '$subjectId homeworks');
      expect(
        challenges.length,
        greaterThan(1),
        reason: '$subjectId challenges',
      );
      expect(quiz.length, greaterThan(2), reason: '$subjectId quiz');
      expect(homeworks.length, lessThanOrEqualTo(8));
      expect(challenges.length, lessThanOrEqualTo(8));
      expect(quiz.length, lessThanOrEqualTo(8));
      expect(
        homeworks.map((Homework h) => h.order),
        List<int>.generate(homeworks.length, (int i) => i + 1),
      );
      expect(
        homeworks.map((Homework h) => h.id).toSet(),
        hasLength(homeworks.length),
        reason: '$subjectId homework ids unique',
      );
      expect(
        challenges.map((Challenge c) => c.title).toSet(),
        hasLength(challenges.length),
        reason: '$subjectId challenge titles unique',
      );
      expect(
        quiz.map((QuizQuestion q) => q.question).toSet(),
        hasLength(quiz.length),
        reason: '$subjectId quiz questions distinct',
      );
      for (final QuizQuestion q in quiz) {
        expect(q.grade, 'grade_1');
        expect(q.options, contains(q.correctAnswer));
      }
    }

    // Spot-check the new Grade 1 items.
    final List<Homework> scienceHw = GradeCurriculum.homeworksForGrade(
      'science',
      'grade_1',
    );
    expect(
      scienceHw.map((Homework h) => h.title),
      containsAll(<String>[
        'واجب الحيوانات الأليفة',
        'واجب النباتات تنمو',
        'واجب الماء من حولنا',
        'واجب مراجعة الحواس والأصدقاء',
      ]),
    );
    final List<Challenge> englishChallenges =
        GradeCurriculum.challengesForGrade('english', 'grade_1');
    expect(
      englishChallenges.map((Challenge c) => c.title),
      containsAll(<String>[
        'تحدي الحروف الملونة',
        'تحدي ألواني الجميلة',
        'تحدي أجزاء جسمي',
        'تحدي كلماتي الأولى في الفصل',
      ]),
    );

    // Untouched Grade 1 subjects keep their original counts.
    for (final String subjectId in <String>['arabic', 'math']) {
      expect(
        GradeCurriculum.homeworksForGrade(subjectId, 'grade_1'),
        hasLength(2),
      );
      expect(
        GradeCurriculum.challengesForGrade(subjectId, 'grade_1'),
        hasLength(1),
      );
      expect(
        GradeCurriculum.quizQuestionsFor(subjectId, 'grade_1'),
        hasLength(2),
      );
    }
  });

  test('Grade 2 expanded across all subjects, every list <= 8', () {
    for (final String subjectId in GradeCurriculum.subjectIds) {
      final List<Lesson> lessons = GradeCurriculum.lessonsForGrade(
        subjectId,
        'grade_2',
      );
      final List<Homework> homeworks = GradeCurriculum.homeworksForGrade(
        subjectId,
        'grade_2',
      );
      final List<Challenge> challenges = GradeCurriculum.challengesForGrade(
        subjectId,
        'grade_2',
      );
      final List<QuizQuestion> quiz = GradeCurriculum.quizQuestionsFor(
        subjectId,
        'grade_2',
      );

      expect(lessons.length, greaterThan(3), reason: '$subjectId lessons');
      expect(homeworks.length, greaterThan(2), reason: '$subjectId homeworks');
      expect(
        challenges.length,
        greaterThan(1),
        reason: '$subjectId challenges',
      );
      expect(quiz.length, greaterThan(2), reason: '$subjectId quiz');

      expect(
        lessons.length,
        lessThanOrEqualTo(8),
        reason: '$subjectId lessons cap',
      );
      expect(
        homeworks.length,
        lessThanOrEqualTo(8),
        reason: '$subjectId hw cap',
      );
      expect(
        challenges.length,
        lessThanOrEqualTo(8),
        reason: '$subjectId ch cap',
      );
      expect(quiz.length, lessThanOrEqualTo(8), reason: '$subjectId quiz cap');

      expect(
        lessons.map((Lesson l) => l.id).toSet(),
        hasLength(lessons.length),
      );
      expect(
        homeworks.map((Homework h) => h.order),
        List<int>.generate(homeworks.length, (int i) => i + 1),
        reason: '$subjectId homework order',
      );

      // Challenge questions differ per challenge within the subject.
      final Set<String> challengeQuestionTexts = <String>{};
      for (final Challenge challenge in challenges) {
        final List<QuizQuestion> questions =
            GradeCurriculum.questionsForActivity(challenge.id, 'challenge');
        expect(questions, hasLength(3), reason: '$subjectId ${challenge.id}');
        for (final QuizQuestion q in questions) {
          expect(q.parentType, 'challenge');
          expect(q.grade, 'grade_2');
          expect(q.options, contains(q.correctAnswer));
          expect(
            challengeQuestionTexts.add(q.question),
            isTrue,
            reason: '$subjectId duplicate challenge question: ${q.question}',
          );
        }
      }

      // Quiz questions are distinct and grade-correct.
      expect(
        quiz.map((QuizQuestion q) => q.question).toSet(),
        hasLength(quiz.length),
        reason: '$subjectId quiz distinct',
      );
      expect(quiz.every((QuizQuestion q) => q.grade == 'grade_2'), isTrue);
    }
  });

  test('ContentService serves the expanded lists offline', () async {
    final ContentService content = ContentService();

    final List<Homework> scienceHw = await content.getHomeworks(
      'science',
      grade: 'grade_1',
    );
    expect(scienceHw.length, greaterThan(2));
    expect(scienceHw.length, lessThanOrEqualTo(8));
    expect(
      scienceHw.map((Homework h) => h.order),
      List<int>.generate(scienceHw.length, (int i) => i + 1),
    );

    final List<Challenge> mathChallenges = await content.getChallenges(
      'math',
      grade: 'grade_2',
    );
    expect(mathChallenges.length, greaterThan(1));
    expect(mathChallenges.length, lessThanOrEqualTo(8));
    expect(mathChallenges.every((Challenge c) => c.grade == 'grade_2'), isTrue);

    final List<Lesson> arabicLessons = await content.getLessons(
      'arabic',
      grade: 'grade_2',
    );
    expect(arabicLessons.length, greaterThan(3));
    expect(arabicLessons.length, lessThanOrEqualTo(8));

    final List<QuizQuestion> englishQuiz = await content.getQuizQuestions(
      'english',
      grade: 'grade_2',
    );
    expect(englishQuiz.length, greaterThan(2));
    expect(englishQuiz.length, lessThanOrEqualTo(8));
    expect(englishQuiz.every((QuizQuestion q) => q.grade == 'grade_2'), isTrue);

    // A Grade 2 challenge activity loads its own grade's questions.
    final SolveActivity activity = await content.getChallengeActivity(
      mathChallenges.last,
    );
    expect(activity.questions, hasLength(3));
    expect(
      activity.questions.every((QuizQuestion q) => q.grade == 'grade_2'),
      isTrue,
    );
  });
}
