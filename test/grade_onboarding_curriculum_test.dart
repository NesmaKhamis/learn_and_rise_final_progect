import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/grade/grade_onboarding.dart';
import 'package:learn_and_rise_final_progect/core/grade/student_grade.dart';
import 'package:learn_and_rise_final_progect/data/curriculum/grade_curriculum.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/content_service.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/home/view/home_screen.dart';
import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/widget/path_node.dart';
import 'package:learn_and_rise_final_progect/features/lessons_list/view/lessons_list_screen.dart';
import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/list_of_homeworks_screen.dart';
import 'package:learn_and_rise_final_progect/features/my_profile/view/my_profile_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_child_progress_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_reports_screen.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for the grade/level onboarding + multi-grade curriculum:
///
///  (a) login-first, one-time grade selection; subsequent logins/restarts
///      skip Level Selection and land directly on Student Home
///  (b) the saved grade is displayed consistently (and reactively) on
///      Student Home, «حسابي» / My Profile, Home subject map and the
///      Parent dashboard/reports/progress/controls screens
///  (c) Grade 1/2/3 have distinct lessons & homeworks in the same UI,
///      with working search and sequential homework unlocking preserved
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

  Future<void> pumpRoutedApp(WidgetTester tester) async {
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
            initialRoute: AppRoutes.splash,
            getPages: AppPages.routes,
          );
        },
      ),
    );
    await tester.pump();
  }

  Subject mathSubjectFor(String grade) => Subject(
    id: 'math',
    title: 'الرياضيات',
    description: '',
    grade: grade,
    order: 2,
    isActive: true,
  );

  // ---------------------------------------------------------------------------
  // Grade identity + routing rules (pure)
  // ---------------------------------------------------------------------------

  test('StudentGrade normalizes every stored representation', () {
    expect(StudentGrade.normalizeGradeId('grade_1'), 'grade_1');
    expect(StudentGrade.normalizeGradeId('grade2'), 'grade_2');
    expect(StudentGrade.normalizeGradeId(' GRADE_3 '), 'grade_3');
    expect(StudentGrade.normalizeGradeId('الصف الثاني'), 'grade_2');
    expect(StudentGrade.normalizeGradeId('الصف الثالث الابتدائي'), 'grade_3');
    expect(StudentGrade.normalizeGradeId('2'), 'grade_2');
    expect(StudentGrade.normalizeGradeId(''), isNull);
    expect(StudentGrade.normalizeGradeId(null), isNull);
    expect(StudentGrade.normalizeGradeId('grade_9'), isNull);

    expect(StudentGrade.titleForId('grade_1'), 'الصف الأول');
    expect(StudentGrade.titleForId('grade_2'), 'الصف الثاني');
    expect(StudentGrade.titleForId('grade_3'), 'الصف الثالث');
    expect(StudentGrade.parentTitleForId('grade_3'), 'الصف الثالث الابتدائي');
  });

  test('GradeOnboarding routes: saved grade skips selection, else once', () {
    expect(
      GradeOnboarding.routeAfterLogin(hasSavedGrade: true),
      AppRoutes.homeShell,
    );
    expect(
      GradeOnboarding.routeAfterLogin(hasSavedGrade: false),
      AppRoutes.avatarSelection,
    );
    expect(
      GradeOnboarding.routeOnLaunch(hasRealStudent: true, hasSavedGrade: true),
      AppRoutes.homeShell,
    );
    expect(
      GradeOnboarding.routeOnLaunch(hasRealStudent: true, hasSavedGrade: false),
      AppRoutes.levelSelection,
    );
    expect(
      GradeOnboarding.routeOnLaunch(
        hasRealStudent: false,
        hasSavedGrade: false,
      ),
      AppRoutes.welcome,
    );
    expect(
      GradeOnboarding.routeAfterAvatar(hasSavedGrade: false),
      AppRoutes.levelSelection,
    );
    expect(
      GradeOnboarding.routeAfterAvatar(hasSavedGrade: true),
      AppRoutes.homeShell,
    );
  });

  // ---------------------------------------------------------------------------
  // (a) One-time selection persisted per student
  // ---------------------------------------------------------------------------

  test('grade selection persists per student and survives re-login', () async {
    // First login: no grade anywhere -> selection still pending.
    await service.establishStudentSession(
      studentId: 'student-a',
      name: 'ليان خالد',
      code: '7788',
    );
    expect(service.hasCompletedGradeSelection, isFalse);
    expect(service.savedGradeId, isNull);
    expect(service.savedGradeTitle, '');

    // Choosing persists immediately (local + reactive).
    await service.saveGradeSelection('grade_2');
    expect(service.hasCompletedGradeSelection, isTrue);
    expect(service.savedGradeId, 'grade_2');
    expect(service.savedGradeTitle, 'الصف الثاني');
    expect(service.sessionGradeId.value, 'grade_2');

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_session_level'), 'grade_2');
    expect(prefs.getString('student_selected_grade_student-a'), 'grade_2');
    expect(
      prefs.getBool('student_grade_selection_completed_student-a'),
      isTrue,
    );
    expect(prefs.getString('linked_student_level'), 'grade_2');

    // Logout keeps the per-student grade, clears the session grade.
    await service.signOutSession();
    expect(service.savedGradeId, isNull);
    expect(service.hasCompletedGradeSelection, isFalse);
    expect(service.linkedSavedGradeId, 'grade_2');

    // Subsequent login for the same student (no Firestore grade supplied)
    // restores the saved grade -> entry routing goes straight to Home.
    await service.establishStudentSession(
      studentId: 'student-a',
      name: 'ليان خالد',
      code: '7788',
    );
    expect(service.hasCompletedGradeSelection, isTrue);
    expect(service.savedGradeId, 'grade_2');
    expect(
      GradeOnboarding.routeAfterLogin(
        hasSavedGrade: service.hasCompletedGradeSelection,
      ),
      AppRoutes.homeShell,
    );

    // A different student on the same device does NOT inherit the grade.
    await service.establishStudentSession(
      studentId: 'student-b',
      name: 'عمر أحمد',
      code: '1111',
    );
    expect(service.savedGradeId, isNull);
    expect(service.hasCompletedGradeSelection, isFalse);
    expect(service.linkedStudentLevel, isNull);
  });

  testWidgets('splash resumes selection once, then home on restart', (
    tester,
  ) async {
    // Logged in, grade never chosen -> Splash routes to Level Selection.
    await service.establishStudentSession(
      studentId: 'student-splash',
      name: 'سارة أحمد',
      code: '4321',
    );

    await pumpRoutedApp(tester);
    // Splash stays visible for 6 seconds before routing.
    await tester.pump(const Duration(seconds: 10));
    await pumpSteps(tester, 15);

    expect(Get.currentRoute, AppRoutes.levelSelection);
    expect(find.text('اختر صفك الدراسي'), findsOneWidget);
    expect(find.text('الصف الثاني'), findsOneWidget);

    // Pick Grade 2: persisted + routed straight to Student Home.
    await tester.tap(find.text('الصف الثاني'));
    await pumpSteps(tester, 20);

    expect(service.savedGradeId, 'grade_2');
    expect(Get.currentRoute, AppRoutes.homeShell);
    expect(find.text('الصف الثاني'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Simulated restart: fresh app -> Splash skips selection entirely.
    await pumpRoutedApp(tester);
    // Splash stays visible for 6 seconds before routing.
    await tester.pump(const Duration(seconds: 10));
    await pumpSteps(tester, 15);

    expect(Get.currentRoute, AppRoutes.homeShell);
    expect(find.text('الصف الثاني'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // (b) Consistent reactive grade display
  // ---------------------------------------------------------------------------

  testWidgets('saved grade shows on Home, حسابي, My Profile and Parent', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-display',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_3',
    );

    // Student Home greeting card.
    await pumpHome(tester, const DashboardScreen());
    await pumpSteps(tester, 10);
    expect(find.text('الصف الثالث'), findsWidgets);

    // «حسابي» (profile tab) + manual-switch entry.
    await pumpHome(tester, const ProfileScreen());
    await pumpSteps(tester, 10);
    expect(find.text('الصف الثالث'), findsWidgets);
    expect(find.text('تغيير الصف الدراسي'), findsOneWidget);

    // My Profile (ملفي الشخصي).
    await pumpHome(tester, const MyProfileScreen());
    await pumpSteps(tester, 10);
    expect(find.text('الصف الثالث'), findsWidgets);
    expect(find.text('تغيير الصف الدراسي'), findsOneWidget);

    // Subject-map home header badge.
    await pumpHome(tester, const HomeScreen());
    await pumpSteps(tester, 15);
    expect(find.text('الصف الثالث'), findsWidgets);

    // Parent: controller identity + reports + child progress screens.
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);
    expect(controller.activeChild.name, 'ليان خالد');
    expect(controller.activeChild.grade, 'الصف الثالث الابتدائي');
    expect(controller.activeChildGradeLabel, 'الصف الثالث الابتدائي');

    await pumpHome(tester, const ParentReportsScreen());
    await pumpSteps(tester, 10);
    expect(find.text('الصف الثالث الابتدائي'), findsWidgets);

    await pumpHome(tester, const ParentChildProgressScreen());
    await pumpSteps(tester, 10);
    expect(find.textContaining('الصف الثالث الابتدائي'), findsWidgets);
  });

  testWidgets('grade labels rebuild reactively on a manual switch', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-switch',
      name: 'عمر أحمد',
      code: '1111',
      level: 'grade_3',
    );

    await pumpHome(tester, const ProfileScreen());
    await pumpSteps(tester, 10);
    expect(find.text('الصف الثالث'), findsWidgets);

    await service.saveGradeSelection('grade_1');
    await pumpSteps(tester, 10);

    expect(find.text('الصف الأول'), findsWidgets);
    expect(find.text('الصف الثالث'), findsNothing);
    expect(service.savedGradeTitle, 'الصف الأول');

    // Parent view follows the same saved grade.
    final ParentController controller = Get.put(ParentController());
    await pumpSteps(tester, 10);
    expect(controller.activeChild.grade, 'الصف الأول الابتدائي');
  });

  // ---------------------------------------------------------------------------
  // (c) Distinct per-grade lessons & homeworks (same UI)
  // ---------------------------------------------------------------------------

  test('catalog: lessons/homeworks/questions differ across grades', () {
    const List<String> grades = <String>['grade_1', 'grade_2', 'grade_3'];

    for (final String subjectId in GradeCurriculum.subjectIds) {
      final Map<String, Set<String>> lessonTitles = <String, Set<String>>{};
      final Map<String, Set<String>> homeworkTitles = <String, Set<String>>{};
      final Map<String, Set<String>> questionTexts = <String, Set<String>>{};

      for (final String grade in grades) {
        final List<Lesson> lessons = GradeCurriculum.lessonsForGrade(
          subjectId,
          grade,
        );
        final List<Homework> homeworks = GradeCurriculum.homeworksForGrade(
          subjectId,
          grade,
        );
        final bool expandedHomeworks =
            grade == 'grade_2' ||
            grade == 'grade_3' ||
            (grade == 'grade_1' &&
                (subjectId == 'science' || subjectId == 'english'));
        expect(
          lessons,
          hasLength(
            grade == 'grade_1'
                ? 3
                : grade == 'grade_3'
                ? 8
                : 6,
          ),
          reason: '$subjectId $grade lessons',
        );
        expect(
          homeworks,
          hasLength(
            grade == 'grade_3'
                ? 8
                : expandedHomeworks
                ? 6
                : 2,
          ),
          reason: '$subjectId $grade homeworks',
        );
        expect(lessons.length, lessThanOrEqualTo(8));
        expect(homeworks.length, lessThanOrEqualTo(8));
        expect(
          lessons.every((Lesson l) => l.grade == grade),
          isTrue,
          reason: '$subjectId $grade lesson grades',
        );
        expect(homeworks.every((Homework h) => h.grade == grade), isTrue);
        expect(
          homeworks.map((Homework h) => h.order),
          List<int>.generate(homeworks.length, (int i) => i + 1),
          reason: '$subjectId $grade homework order',
        );

        lessonTitles[grade] = lessons.map((Lesson l) => l.title).toSet();
        homeworkTitles[grade] = homeworks.map((Homework h) => h.title).toSet();
        questionTexts[grade] = <String>{
          for (final Homework h in homeworks)
            ...GradeCurriculum.questionsForActivity(
              h.id,
              'homework',
            ).map((QuizQuestion q) => q.question),
        };

        // Every catalog question is answerable (correct answer is offered).
        for (final Homework h in homeworks) {
          final List<QuizQuestion> questions =
              GradeCurriculum.questionsForActivity(h.id, 'homework');
          expect(questions, hasLength(3));
          for (final QuizQuestion q in questions) {
            expect(q.options, contains(q.correctAnswer));
            expect(q.grade, grade);
          }
        }
      }

      // Pairwise disjoint: no shared lesson/homework/question across grades.
      for (int i = 0; i < grades.length; i++) {
        for (int j = i + 1; j < grades.length; j++) {
          expect(
            lessonTitles[grades[i]]!.intersection(lessonTitles[grades[j]]!),
            isEmpty,
            reason: '$subjectId lessons ${grades[i]} vs ${grades[j]}',
          );
          expect(
            homeworkTitles[grades[i]]!.intersection(homeworkTitles[grades[j]]!),
            isEmpty,
            reason: '$subjectId homeworks ${grades[i]} vs ${grades[j]}',
          );
          expect(
            questionTexts[grades[i]]!.intersection(questionTexts[grades[j]]!),
            isEmpty,
            reason: '$subjectId questions ${grades[i]} vs ${grades[j]}',
          );
        }
      }
    }
  });

  test('ContentService serves distinct offline content per grade', () async {
    final ContentService content = ContentService();

    for (final String subjectId in GradeCurriculum.subjectIds) {
      final List<Lesson> g1 = await content.getLessons(
        subjectId,
        grade: 'grade_1',
      );
      final List<Lesson> g2 = await content.getLessons(
        subjectId,
        grade: 'grade_2',
      );
      final List<Lesson> g3 = await content.getLessons(
        subjectId,
        grade: 'grade_3',
      );
      expect(g1.map((Lesson l) => l.grade).toSet(), <String>{'grade_1'});
      expect(g2.map((Lesson l) => l.grade).toSet(), <String>{'grade_2'});
      expect(g3.map((Lesson l) => l.grade).toSet(), <String>{'grade_3'});
      expect(
        g1
            .map((Lesson l) => l.title)
            .toSet()
            .intersection(g2.map((Lesson l) => l.title).toSet()),
        isEmpty,
      );
      expect(
        g2
            .map((Lesson l) => l.title)
            .toSet()
            .intersection(g3.map((Lesson l) => l.title).toSet()),
        isEmpty,
      );

      final List<Homework> h1 = await content.getHomeworks(
        subjectId,
        grade: 'grade_1',
      );
      final List<Homework> h3 = await content.getHomeworks(
        subjectId,
        grade: 'grade_3',
      );
      expect(
        h1.map((Homework h) => h.order),
        List<int>.generate(h1.length, (int i) => i + 1),
      );
      expect(h1.length, lessThanOrEqualTo(8));
      expect(
        h1
            .map((Homework h) => h.title)
            .toSet()
            .intersection(h3.map((Homework h) => h.title).toSet()),
        isEmpty,
      );

      // Homework activity questions come from the homework's own grade.
      final SolveActivity activity = await content.getHomeworkActivity(
        h3.first,
      );
      expect(activity.questions, hasLength(3));
      expect(
        activity.questions.every((QuizQuestion q) => q.grade == 'grade_3'),
        isTrue,
      );
    }

    // Grade-filtered subjects carry the requested grade.
    final List<Subject> subjects = await content.getSubjects(grade: 'grade_2');
    expect(subjects, hasLength(4));
    expect(subjects.every((Subject s) => s.grade == 'grade_2'), isTrue);
  });

  testWidgets('lessons list shows each grade its own lessons (+search)', (
    tester,
  ) async {
    // Grade 1 math: counting to 20, not the Grade 3 lesson.
    await pumpHome(
      tester,
      LessonsListScreen(
        key: const ValueKey<String>('grade_1'),
        subject: mathSubjectFor('grade_1'),
      ),
    );
    await pumpSteps(tester, 20);
    expect(find.text('العدّ حتى ٢٠'), findsOneWidget);
    expect(find.text('المحيط والمساحة البسيطة'), findsNothing);

    // Grade 3 math: its own lessons, and search still works inside them.
    await pumpHome(
      tester,
      LessonsListScreen(
        key: const ValueKey<String>('grade_3'),
        subject: mathSubjectFor('grade_3'),
      ),
    );
    await pumpSteps(tester, 20);
    expect(find.text('الضرب والقسمة بطلاقة'), findsOneWidget);
    expect(find.text('العدّ حتى ٢٠'), findsNothing);

    await tester.enterText(find.byType(TextField), 'المحيط');
    await pumpSteps(tester, 5);
    expect(find.text('المحيط والمساحة البسيطة'), findsOneWidget);
    expect(find.text('الضرب والقسمة بطلاقة'), findsNothing);
  });

  testWidgets('grade 2 homework path unlocks sequentially (same UI)', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-hw',
      name: 'عمر أحمد',
      code: '6666',
      level: 'grade_2',
    );

    await pumpHome(
      tester,
      ListOfHomeworksScreen(subject: mathSubjectFor('grade_2')),
    );
    await pumpSteps(tester, 20);

    final List<Homework> grade2MathHomeworks =
        GradeCurriculum.homeworksForGrade('math', 'grade_2');
    final List<PathNode> nodes = tester
        .widgetList<PathNode>(find.byType(PathNode))
        .toList();
    expect(nodes, hasLength(grade2MathHomeworks.length));
    expect(nodes.first.isLocked, isFalse);
    expect(nodes.skip(1).every((PathNode n) => n.isLocked), isTrue);

    final String firstHomeworkId = GradeCurriculum.homeworksForGrade(
      'math',
      'grade_2',
    ).first.id;
    await service.saveHomeworkProgress(
      homeworkId: firstHomeworkId,
      isCompleted: true,
      points: 50,
      subjectId: 'math',
    );
    await pumpSteps(tester, 5);

    final List<PathNode> updated = tester
        .widgetList<PathNode>(find.byType(PathNode))
        .toList();
    expect(updated.first.isCompleted, isTrue);
    expect(updated.first.isLocked, isFalse);
    expect(updated[1].isLocked, isFalse);
    expect(updated.skip(2).every((PathNode n) => n.isLocked), isTrue);
    expect(tester.takeException(), isNull);
  });
}
