import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/core/utils/arabic_search.dart';
import 'package:learn_and_rise_final_progect/core/widgets/success_celebration.dart';
import 'package:learn_and_rise_final_progect/data/curriculum/grade_curriculum.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/classroom_repository.dart';
import 'package:learn_and_rise_final_progect/data/services/classroom_service.dart';
import 'package:learn_and_rise_final_progect/data/services/parent_session.dart';
import 'package:learn_and_rise_final_progect/data/services/firestore_seed_service.dart';
import 'package:learn_and_rise_final_progect/data/services/teacher_session.dart';
import 'package:learn_and_rise_final_progect/features/teacher/controllers/teacher_login_controller.dart';
import 'package:learn_and_rise_final_progect/features/teacher/view/teacher_login_screen.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:learn_and_rise_final_progect/features/math_homework/view/math_homework.dart';
import 'package:learn_and_rise_final_progect/features/math_challenges/view/widgets/build_welcome_banner.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:learn_and_rise_final_progect/features/parent/models/parent_models.dart';
import 'package:learn_and_rise_final_progect/features/teacher/controllers/teacher_controller.dart';
import 'package:learn_and_rise_final_progect/features/teacher/view/teacher_portal_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Covers the five ecosystem enhancements:
///  * parent removal/unlinking with a safe active-child fallback
///  * dynamic teacher name/subject without hardcoded identity
///  * substantially expanded Grade 3 content
///  * dynamic student name in math banners instead of «جوري»
///  * forgiving Arabic search combined with the grade filter + clear button
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppProgressService.instance.clear();
    await TeacherSession.instance.clear();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpSteps(WidgetTester tester, [int times = 12]) async {
    for (int i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  StudentModel student({
    required String id,
    required String name,
    required String grade,
    List<String> parentIds = const <String>[],
    List<String> parentNames = const <String>[],
  }) {
    return StudentModel(
      studentId: id,
      fullName: name,
      username: 'user_$id',
      loginCode: '1111',
      grade: grade,
      parentLinkCode: 'LR-$id',
      parentIds: parentIds,
      parentNames: parentNames,
    );
  }

  Future<void> pumpApp(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            home: screen,
          );
        },
      ),
    );
    await tester.pump();
  }

  Future<void> pumpRoutedApp(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            initialRoute: initialRoute,
            getPages: AppPages.routes,
          );
        },
      ),
    );
    await tester.pump();
  }

  // ---------------------------------------------------------------------------
  // (a) Parent removes/unlinks a child + active fallback
  // ---------------------------------------------------------------------------

  testWidgets(
    'parent removal deletes last-parent child and unlinks shared one',
    (tester) async {
      final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
      memory.seedStudents(<StudentModel>[
        student(
          id: 's1',
          name: 'ليان خالد',
          grade: '3',
          parentIds: <String>['parent-1'],
          parentNames: <String>['أم ليان'],
        ),
        student(
          id: 's2',
          name: 'عمر أحمد',
          grade: '1',
          parentIds: <String>['parent-1'],
          parentNames: <String>['أم ليان'],
        ),
        student(
          id: 's3',
          name: 'سارة علي',
          grade: '2',
          parentIds: <String>['parent-1', 'parent-2'],
          parentNames: <String>['أم سارة', 'أم سارة الثانية'],
        ),
      ]);
      final ClassroomService service = ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      );
      final ParentController controller = ParentController(
        classroomService: service,
        parentSession: ParentSession(
          parentId: 'parent-1',
          parentName: 'أم ليان',
        ),
      );
      Get.put<ParentController>(controller);
      await pumpSteps(tester);

      expect(controller.children.map((ParentChild c) => c.id), contains('s1'));
      controller.selectChild(
        controller.children.indexWhere((ParentChild c) => c.id == 's1'),
      );

      // s1 has only this parent -> the student record is deleted.
      final ParentChildRemovalResult deleted = await controller.removeChild(
        controller.children.firstWhere((ParentChild c) => c.id == 's1'),
      );
      await pumpSteps(tester);

      expect(deleted.isSuccess, isTrue);
      expect(deleted.deletedStudent, isTrue);
      expect(
        memory.students.any((StudentModel s) => s.studentId == 's1'),
        isFalse,
      );
      expect(controller.children.any((ParentChild c) => c.id == 's1'), isFalse);

      // The active selection safely moves to another linked child.
      expect(controller.activeChild.id, isNot('s1'));
      expect(controller.activeChild.id, isNot('none'));
      expect(
        controller.activeChildIndex.value,
        lessThan(controller.children.length),
      );

      // s3 has a second parent -> only this parent's link is removed.
      final ParentChildRemovalResult unlinked = await controller.removeChild(
        controller.children.firstWhere((ParentChild c) => c.id == 's3'),
      );
      await pumpSteps(tester);

      expect(unlinked.isSuccess, isTrue);
      expect(unlinked.deletedStudent, isFalse);
      final StudentModel shared = memory.students.firstWhere(
        (StudentModel s) => s.studentId == 's3',
      );
      expect(shared.parentIds, <String>['parent-2']);
      expect(controller.children.any((ParentChild c) => c.id == 's3'), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('removing the only child leaves a clean add-child state', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'only',
        name: 'آدم',
        grade: '2',
        parentIds: <String>['parent-1'],
      ),
    ]);
    final ParentController controller = ParentController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
      parentSession: ParentSession(parentId: 'parent-1'),
    );
    Get.put<ParentController>(controller);
    await pumpSteps(tester);

    await controller.removeChild(
      controller.children.firstWhere((ParentChild c) => c.id == 'only'),
    );
    await pumpSteps(tester);

    expect(controller.children, hasLength(1));
    expect(controller.children.single.id, 'none');
    expect(controller.activeChild.id, 'none');
    expect(controller.activeChildIndex.value, 0);
    expect(controller.hasRealChildren, isFalse);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // (b) Dynamic teacher identity and subject
  // ---------------------------------------------------------------------------

  testWidgets('teacher name and subject come from the selected profile', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 's1',
        name: 'ليان خالد',
        grade: '3',
        parentIds: <String>['p1'],
        parentNames: <String>['أم ليان'],
      ),
    ]);
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );

    final TeacherModel mathTeacher = TeacherModel(
      teacherId: 'teacher-math',
      teacherName: 'أ. سارة المطيري',
      subject: 'math',
      gradeNumbers: const <String>['1', '2', '3'],
    );
    final TeacherController controller = TeacherController(
      classroomService: service,
      teacher: mathTeacher,
    );
    Get.put<TeacherController>(controller);
    await pumpSteps(tester);

    expect(controller.teacher.teacherName, 'أ. سارة المطيري');
    expect(controller.teacher.subjectLabel, 'الرياضيات');

    await controller.sendNoteToStudent(
      controller.students.firstWhere((StudentModel s) => s.studentId == 's1'),
      'أداء ممتاز في الكسور.',
    );
    final AppNotificationModel note = memory.notifications.single;
    expect(note.teacherName, 'أ. سارة المطيري');
    expect(note.subject, 'math');
    expect(note.title, contains('أ. سارة المطيري'));

    // No hardcoded personal identity in the offline fallback.
    expect(TeacherModel.demo().teacherName, 'المعلم');
    expect(TeacherModel.demo().teacherName, isNot('أ. منى العتيبي'));

    // An explicit subject selection keeps the teacher's own name.
    controller.selectSubject('science');
    expect(controller.teacher.teacherName, 'أ. سارة المطيري');
    expect(controller.teacher.subjectLabel, 'العلوم');
    expect(controller.teacher.subject, 'science');
  });

  // ---------------------------------------------------------------------------
  // (c) Expanded Grade 3 content
  // ---------------------------------------------------------------------------

  test('Grade 3 lessons, homeworks, questions and challenges are expanded', () {
    for (final String subjectId in GradeCurriculum.subjectIds) {
      final List<Lesson> lessons = GradeCurriculum.lessonsForGrade(
        subjectId,
        'grade_3',
      );
      final List<Homework> homeworks = GradeCurriculum.homeworksForGrade(
        subjectId,
        'grade_3',
      );
      final List<Challenge> challenges = GradeCurriculum.challengesForGrade(
        subjectId,
        'grade_3',
      );
      final List<QuizQuestion> quiz = GradeCurriculum.quizQuestionsFor(
        subjectId,
        'grade_3',
      );

      expect(lessons.length, 8, reason: subjectId);
      expect(homeworks.length, 8, reason: subjectId);
      expect(challenges.length, 6, reason: subjectId);
      expect(quiz.length, 8, reason: '$subjectId quiz');

      expect(
        lessons.map((Lesson l) => l.title).toSet(),
        hasLength(lessons.length),
        reason: '$subjectId lesson titles unique',
      );
      expect(
        homeworks.map((Homework h) => h.title).toSet(),
        hasLength(homeworks.length),
        reason: '$subjectId homework titles unique',
      );
      expect(
        challenges.map((Challenge c) => c.title).toSet(),
        hasLength(challenges.length),
        reason: '$subjectId challenge titles unique',
      );
      expect(
        homeworks.map((Homework h) => h.order),
        List<int>.generate(homeworks.length, (int i) => i + 1),
      );

      for (final Homework homework in homeworks) {
        final List<QuizQuestion> questions =
            GradeCurriculum.questionsForActivity(homework.id, 'homework');
        expect(questions, hasLength(3), reason: homework.id);
        for (final QuizQuestion question in questions) {
          expect(question.grade, 'grade_3');
          expect(question.options, contains(question.correctAnswer));
        }
      }

      for (final Challenge challenge in challenges) {
        expect(
          GradeCurriculum.questionsForActivity(challenge.id, 'challenge'),
          hasLength(3),
          reason: challenge.id,
        );
      }
    }
  });

  // ---------------------------------------------------------------------------
  // (d) Dynamic student name in the math homework banner
  // ---------------------------------------------------------------------------

  testWidgets('math homework banner shows the active student name', (
    tester,
  ) async {
    await AppProgressService.instance.establishStudentSession(
      studentId: 'student-math',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_3',
    );

    const Subject subject = Subject(
      id: 'math',
      title: 'الرياضيات',
      description: '',
      grade: 'grade_3',
      order: 2,
      isActive: true,
    );
    final SolveActivity activity = SolveActivity(
      id: 'math_hw_demo',
      title: 'واجب الرياضيات',
      description: 'تمرين سريع',
      type: SolveActivityType.homework,
      pointsReward: 50,
      starsReward: 3,
      questions: <QuizQuestion>[
        const QuizQuestion(
          id: 'q1',
          subjectId: 'math',
          parentId: 'math_hw_demo',
          parentType: 'homework',
          question: '٥ + ٣ = ؟',
          options: <String>['8', '7', '9'],
          correctAnswer: '8',
          type: 'multiple_choice',
          grade: 'grade_3',
        ),
      ],
    );

    await pumpApp(
      tester,
      MathHomeworkScreen(
        args: SolveFlowArgs(subject: subject, activity: activity),
      ),
    );
    await pumpSteps(tester, 6);

    expect(find.textContaining('ليان خالد'), findsWidgets);
    expect(find.textContaining('جوري'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('challenge welcome banner uses the same dynamic name', (
    tester,
  ) async {
    await AppProgressService.instance.establishStudentSession(
      studentId: 'student-challenge',
      name: 'عمر أحمد',
      code: '1111',
      level: 'grade_2',
    );

    await pumpApp(
      tester,
      Scaffold(
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: buildWelcomeBanner(),
        ),
      ),
    );
    await pumpSteps(tester, 4);

    expect(find.textContaining('عمر أحمد'), findsOneWidget);
    expect(find.textContaining('جوري'), findsNothing);
  });

  // ---------------------------------------------------------------------------
  // (e) Teacher search normalization + grade filter + clear button
  // ---------------------------------------------------------------------------

  test('Arabic search normalizes hamza, taa marbuta, alef maqsura', () {
    expect(normalizeArabicForSearch('  أحمد  '), 'احمد');
    expect(normalizeArabicForSearch('إبراهيم'), 'ابراهيم');
    expect(normalizeArabicForSearch('آدم'), 'ادم');
    expect(normalizeArabicForSearch('مدرسة'), 'مدرسه');
    expect(normalizeArabicForSearch('مصطفى'), 'مصطفي');
    expect(arabicSearchMatches('ليان خالد', ''), isTrue);
    expect(arabicSearchMatches('أحمد سالم', 'احمد'), isTrue);
    expect(arabicSearchMatches('مدرسة النور', 'مدرسه'), isTrue);
  });

  testWidgets('search matches names, parents and grade in real time', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'u1',
        name: 'أحمد سالم',
        grade: '1',
        parentIds: <String>['p1'],
        parentNames: <String>['أم أحمد'],
      ),
      student(
        id: 'u2',
        name: 'إبراهيم خالد',
        grade: '2',
        parentIds: <String>['p2'],
        parentNames: <String>['أبو إبراهيم'],
      ),
      student(
        id: 'u3',
        name: 'آدم يوسف',
        grade: '3',
        parentIds: <String>['p3'],
        parentNames: <String>['أم آدم'],
      ),
      student(
        id: 'u4',
        name: 'ليان علي',
        grade: '2',
        parentIds: <String>['p4'],
        parentNames: <String>['أم ليان'],
      ),
    ]);
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    final TeacherController controller = TeacherController(
      classroomService: service,
    );
    Get.put<TeacherController>(controller);
    await pumpSteps(tester);

    List<String> names() => controller.filteredStudents
        .map((StudentModel s) => s.fullName)
        .toList();

    controller.setSearch('احمد');
    expect(names(), <String>['أحمد سالم']);

    controller.setSearch('  ابراهيم  ');
    expect(names(), <String>['إبراهيم خالد']);

    controller.setSearch('ادم');
    expect(names(), <String>['آدم يوسف']);

    // Parent name.
    controller.setSearch('ام ليان');
    expect(names(), <String>['ليان علي']);

    // Grade label.
    controller.setSearch('الثالث');
    expect(names(), <String>['آدم يوسف']);

    // Search and grade filter combine.
    controller.setGrade(2);
    controller.setSearch('ام');
    expect(names(), <String>['ليان علي']);

    controller.setSearch('ابراهيم');
    expect(names(), <String>['إبراهيم خالد']);

    controller.setGrade(1);
    controller.setSearch('ابراهيم');
    expect(names(), isEmpty);

    controller.setGrade(0);
    controller.setSearch('');
    expect(controller.filteredStudents, hasLength(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher portal clear button resets the live search', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'u1',
        name: 'أحمد سالم',
        grade: '1',
        parentIds: <String>['p1'],
      ),
      student(
        id: 'u2',
        name: 'ليان علي',
        grade: '2',
        parentIds: <String>['p2'],
      ),
      student(
        id: 'u3',
        name: 'آدم يوسف',
        grade: '3',
        parentIds: <String>['p3'],
      ),
    ]);
    final TeacherController controller = TeacherController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
    );
    Get.put<TeacherController>(controller);

    await pumpApp(tester, const TeacherPortalScreen());
    await pumpSteps(tester, 12);

    await tester.enterText(find.byType(TextField), 'احمد');
    await pumpSteps(tester, 4);

    expect(controller.searchQuery.value, 'احمد');
    expect(controller.filteredStudents, hasLength(1));
    expect(find.byTooltip('مسح البحث'), findsOneWidget);

    await tester.tap(find.byTooltip('مسح البحث'));
    await pumpSteps(tester, 4);

    expect(controller.searchQuery.value, isEmpty);
    expect(controller.filteredStudents, hasLength(3));
    expect(find.byTooltip('مسح البحث'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the session student forgets the local identity', (
    tester,
  ) async {
    await AppProgressService.instance.establishStudentSession(
      studentId: 'sess1',
      name: 'آدم خالد',
      code: '4242',
      level: 'grade_2',
    );

    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'sess1',
        name: 'آدم خالد',
        grade: '2',
        parentIds: <String>['parent-1'],
      ),
      student(
        id: 'sib1',
        name: 'ليان خالد',
        grade: '3',
        parentIds: <String>['parent-1'],
      ),
    ]);
    final ParentController controller = ParentController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
      parentSession: ParentSession(parentId: 'parent-1'),
    );
    Get.put<ParentController>(controller);
    await pumpSteps(tester);

    expect(controller.activeChild.id, 'sess1');
    expect(AppProgressService.instance.activeStudentName.value, 'آدم خالد');

    final ParentChildRemovalResult result = await controller.removeChild(
      controller.children.firstWhere((ParentChild c) => c.id == 'sess1'),
    );
    await pumpSteps(tester);

    expect(result.isSuccess, isTrue);
    expect(controller.activeChild.id, 'sib1');
    // The removed child is no longer presented as the device's student.
    expect(AppProgressService.instance.sessionStudentId, isNull);
    expect(AppProgressService.instance.linkedStudentId, isNull);
    expect(
      AppProgressService.instance.activeStudentName.value,
      isNot('آدم خالد'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'teacher profile resolves from the repository when not injected',
    (tester) async {
      final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
      memory.seedTeachers(<TeacherModel>[
        const TeacherModel(
          teacherId: 'teacher-math',
          teacherName: 'أ. سارة المطيري',
          subject: 'math',
          gradeNumbers: <String>['3'],
        ),
      ]);
      final TeacherController controller = TeacherController(
        classroomService: ClassroomService(
          repository: memory,
          fallbackRepository: memory,
        ),
      );
      Get.put<TeacherController>(controller);
      await pumpSteps(tester);

      expect(controller.availableTeachers, hasLength(1));
      expect(controller.teacher.teacherName, 'أ. سارة المطيري');
      expect(controller.teacher.subject, 'math');
      expect(controller.teacher.subjectLabel, 'الرياضيات');
      expect(controller.teacher.teachesGrade(3), isTrue);

      // The neutral placeholder invents neither a name nor a subject.
      expect(TeacherModel.demo().hasResolvedSubject, isFalse);
      expect(TeacherModel.demo().subjectLabel, 'المادة غير محددة');
      expect(TeacherModel.demo(subject: 'math').subject, 'math');
      expect(
        TeacherModel.fromMap('t9', <String, dynamic>{
          'teacherName': 'أ. خالد',
        }).hasResolvedSubject,
        isFalse,
      );
      expect(
        TeacherModel.fromMap('t10', <String, dynamic>{
          'teacherName': 'أ. خالد',
          'subject': 'الرياضيات',
        }).subject,
        'math',
      );
    },
  );

  test('Arabic search ignores tatweel and vowel marks', () {
    expect(normalizeArabicForSearch('أحــمد'), 'احمد');
    expect(arabicSearchMatches('مُدَرِّسَة النور', 'مدرسه'), isTrue);
    expect(arabicSearchMatches('ليان خالد', 'خالد ليان'), isFalse);
  });

  testWidgets('success animation used by child removal respects motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: SuccessCelebration(
              message: 'تم حذف حساب آدم',
              subtitle: 'حُذف مع إشعاراته.',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('تم حذف حساب آدم'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // (b2) Authenticated teacher login, route protection & portal header
  // ---------------------------------------------------------------------------

  TeacherModel mathTeacherProfile() => const TeacherModel(
    teacherId: 'teacher-math',
    teacherName: 'أ. سارة المطيري',
    subject: 'math',
    gradeNumbers: <String>['1', '2', '3'],
    username: 'sara.math',
    loginCode: '2468',
    email: 'sara@school.edu',
    teacherCode: 'T-MATH-01',
    passcode: '9753',
    role: 'teacher',
    isActive: true,
  );

  testWidgets('teacher login by code opens portal with real name/subject', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedTeachers(<TeacherModel>[mathTeacherProfile()]);
    memory.seedStudents(<StudentModel>[
      student(
        id: 'u1',
        name: 'أحمد سالم',
        grade: '1',
        parentIds: <String>['p1'],
        parentNames: <String>['أحمد علي'],
      ),
      student(id: 'u2', name: 'ليان علي', grade: '2', parentIds: <String>[]),
    ]);
    final TeacherLoginController loginController = TeacherLoginController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
    );
    Get.put<TeacherLoginController>(loginController);

    await pumpRoutedApp(tester, AppRoutes.teacherLogin);
    await pumpSteps(tester);
    expect(find.byType(TeacherLoginScreen), findsOneWidget);
    expect(find.text('تسجيل دخول المعلم'), findsOneWidget);

    // Wrong secret code: error shown, still on login.
    await tester.enterText(find.byType(TextField).at(0), ' t-math-01 ');
    await tester.enterText(find.byType(TextField).at(1), '0000');
    await tester.tap(find.text('تسجيل الدخول'));
    await pumpSteps(tester);
    expect(loginController.errorText.value, contains('غير صحيح'));
    expect(Get.currentRoute, AppRoutes.teacherLogin);

    // Correct Teacher Code + Secret Code: portal opens under real identity.
    await tester.enterText(find.byType(TextField).at(1), '9753');
    await tester.tap(find.text('تسجيل الدخول'));
    await pumpSteps(tester, 16);

    expect(Get.currentRoute, AppRoutes.teacherPortal);
    expect(TeacherSession.instance.isAuthenticated, isTrue);
    expect(
      TeacherSession.instance.currentTeacher?.teacherName,
      'أ. سارة المطيري',
    );
    expect(find.textContaining('أ. سارة المطيري'), findsWidgets);
    expect(find.text('الرياضيات'), findsWidgets);
    expect(find.textContaining('المادة غير محددة'), findsNothing);
    expect(find.text('المعلم'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher login by email resolves the Firestore profile', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedTeachers(<TeacherModel>[mathTeacherProfile()]);
    final TeacherLoginController controller = TeacherLoginController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
      emailSignIn: (String email, String password) async =>
          password == 'secret1' ? 'teacher-math' : null,
    );

    final TeacherModel? bad = await controller.signIn(
      identifier: 'sara@school.edu',
      secret: 'wrong',
    );
    expect(bad, isNull);
    expect(controller.errorText.value, contains('غير صحيحة'));

    final TeacherModel? teacher = await controller.signIn(
      identifier: 'sara@school.edu',
      secret: 'secret1',
    );
    expect(teacher?.teacherName, 'أ. سارة المطيري');
    expect(teacher?.subject, 'math');
    expect(TeacherSession.instance.currentTeacher?.teacherId, 'teacher-math');
  });

  testWidgets('inactive or non-teacher records cannot sign in by code', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedTeachers(<TeacherModel>[
      const TeacherModel(
        teacherId: 'teacher-off',
        teacherName: 'أ. معلم موقوف',
        subject: 'science',
        teacherCode: 'T-SCI-09',
        passcode: '1111',
        role: 'teacher',
        isActive: false,
      ),
      const TeacherModel(
        teacherId: 'user-student',
        teacherName: 'طالب',
        subject: 'math',
        teacherCode: 'T-FAKE-01',
        passcode: '2222',
        role: 'student',
        isActive: true,
      ),
    ]);
    final TeacherLoginController controller = TeacherLoginController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
    );

    expect(
      await controller.signInWithTeacherCode(
        teacherCode: 'T-SCI-09',
        passcode: '1111',
      ),
      isNull,
      reason: 'deactivated teacher is rejected',
    );
    expect(
      await controller.signInWithTeacherCode(
        teacherCode: 'T-FAKE-01',
        passcode: '2222',
      ),
      isNull,
      reason: 'non-teacher role is rejected',
    );
    expect(TeacherSession.instance.isAuthenticated, isFalse);
    expect(controller.errorText.value, contains('غير صحيح'));
  });

  test('default school teachers are defined for auto-seeding', () {
    final List<TeacherModel> defaults = TeacherModel.defaultSeedTeachers;
    expect(defaults, hasLength(4));

    final Map<String, TeacherModel> byCode = <String, TeacherModel>{
      for (final TeacherModel t in defaults) t.teacherCode: t,
    };
    expect(byCode.keys, <String>{
      'T-MATH-01',
      'T-AR-01',
      'T-SCI-01',
      'T-EN-01',
    });

    expect(byCode['T-MATH-01']?.teacherName, 'أ. نسمة خميس');
    expect(byCode['T-MATH-01']?.subject, 'math');
    expect(byCode['T-AR-01']?.teacherName, 'أ. سارة علي');
    expect(byCode['T-AR-01']?.subject, 'arabic');
    expect(byCode['T-SCI-01']?.teacherName, 'أ. منى سعيد');
    expect(byCode['T-SCI-01']?.subject, 'science');
    expect(byCode['T-EN-01']?.teacherName, 'أ. ريم حسن');
    expect(byCode['T-EN-01']?.subject, 'english');

    for (final TeacherModel teacher in defaults) {
      expect(teacher.secretCode, '1234', reason: teacher.teacherCode);
      expect(teacher.role, 'teacher', reason: teacher.teacherCode);
      expect(teacher.isActive, isTrue, reason: teacher.teacherCode);
      expect(teacher.canAccessPortal, isTrue, reason: teacher.teacherCode);
      expect(teacher.gradeNumbers, <String>['1', '2', '3']);
      expect(teacher.toMap()['assignedGrades'], isNull);
      expect(teacher.toMap()['gradeNumbers'], <String>['1', '2', '3']);
    }

    // Seed-service alias exposes the same defaults.
    expect(
      FirestoreSeedService.defaultTeachers.map((t) => t.teacherCode),
      byCode.keys,
    );

    // Round-trip: the seeded map parses back to an eligible teacher.
    final TeacherModel parsed = TeacherModel.fromMap(
      defaults.first.teacherId,
      <String, dynamic>{
        ...defaults.first.toMap(),
        'assignedGrades': <int>[1, 2, 3],
      },
    );
    expect(parsed.canAccessPortal, isTrue);
    expect(parsed.teacherName, 'أ. نسمة خميس');
    expect(parsed.subject, 'math');
    expect(parsed.gradeNumbers, <String>['1', '2', '3']);
  });

  test('missingDefaultTeachers is idempotent by code and id', () {
    expect(
      TeacherModel.missingDefaultTeachers(const <TeacherModel>[]),
      hasLength(4),
    );
    expect(
      TeacherModel.missingDefaultTeachers(TeacherModel.defaultSeedTeachers),
      isEmpty,
    );

    // A manually created account with the same code counts as present.
    final List<TeacherModel> missing =
        TeacherModel.missingDefaultTeachers(const <TeacherModel>[
          TeacherModel(
            teacherId: 'custom-doc',
            teacherName: 'أ. معلم يدوي',
            subject: 'math',
            teacherCode: 't-math-01',
          ),
        ]);
    expect(missing.map((t) => t.teacherCode), <String>[
      'T-AR-01',
      'T-SCI-01',
      'T-EN-01',
    ]);
  });

  test('in-memory seeding adds defaults once and preserves customs', () async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedTeachers(const <TeacherModel>[
      TeacherModel(
        teacherId: 'custom-1',
        teacherName: 'أ. معلم إضافي',
        subject: 'english',
        teacherCode: 'T-CUSTOM-99',
        passcode: '7777',
      ),
    ]);

    expect(memory.seedDefaultTeachersIfNeeded(), 4);
    expect(memory.seedDefaultTeachersIfNeeded(), 0);
    expect((await memory.getTeachers()), hasLength(5));

    final TeacherModel? math = await memory.findTeacherByTeacherCode(
      'T-MATH-01',
      passcode: '1234',
    );
    expect(math?.teacherName, 'أ. نسمة خميس');
    expect(
      await memory.findTeacherByTeacherCode('T-MATH-01', passcode: 'wrong'),
      isNull,
    );
  });

  testWidgets('login auto-seeds defaults on an empty teachers store', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    final TeacherLoginController controller = TeacherLoginController(
      classroomService: service,
    );
    Get.put<TeacherLoginController>(controller);
    await pumpSteps(tester);

    // Bootstrap seeded all four defaults without any manual documents.
    expect(memory.students, isEmpty);
    final List<TeacherModel> teachers = await service.getTeachers();
    expect(teachers, hasLength(4));
    expect(await service.ensureDefaultTeachersSeeded(), 0);

    final TeacherModel? teacher = await controller.signInWithTeacherCode(
      teacherCode: 'T-SCI-01',
      passcode: '1234',
    );
    expect(teacher?.teacherName, 'أ. منى سعيد');
    expect(teacher?.subject, 'science');
    expect(teacher?.subjectLabel, 'العلوم');
    expect(TeacherSession.instance.isAuthenticated, isTrue);
  });

  testWidgets('auto-seeded science teacher logs in to the portal', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    Get.put<TeacherLoginController>(
      TeacherLoginController(
        classroomService: ClassroomService(
          repository: memory,
          fallbackRepository: memory,
        ),
      ),
    );

    await pumpRoutedApp(tester, AppRoutes.teacherLogin);
    await pumpSteps(tester);
    expect(find.text('رمز المعلم'), findsOneWidget);
    expect(find.text('رمز الدخول السري'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'T-SCI-01');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.tap(find.text('تسجيل الدخول'));
    await pumpSteps(tester, 16);

    expect(Get.currentRoute, AppRoutes.teacherPortal);
    expect(find.textContaining('أ. منى سعيد'), findsWidgets);
    expect(find.text('العلوم'), findsWidgets);
    expect(find.textContaining('المادة غير محددة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unauthenticated controller cannot dispatch notes', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'u1',
        name: 'أحمد سالم',
        grade: '1',
        parentIds: <String>['p1'],
        parentNames: <String>['أحمد علي'],
      ),
    ]);
    // No injected teacher and no session: the placeholder may browse in
    // unit contexts but must never send notes.
    final TeacherController controller = TeacherController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
    );
    Get.put<TeacherController>(controller);
    await pumpSteps(tester);

    expect(controller.isAuthenticated, isFalse);
    final int sent = await controller.sendNoteToStudent(
      memory.students.single,
      'ملاحظة تجريبية',
    );
    expect(sent, 0);
    expect(memory.notifications, isEmpty);
  });

  testWidgets('teacher portal route redirects unauthenticated users', (
    tester,
  ) async {
    await pumpRoutedApp(tester, AppRoutes.teacherPortal);
    await pumpSteps(tester, 16);

    expect(Get.currentRoute, AppRoutes.teacherLogin);
    expect(find.byType(TeacherLoginScreen), findsOneWidget);
    expect(find.text('بوابة المعلم'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user selection routes teacher tap to login, not portal', (
    tester,
  ) async {
    await pumpRoutedApp(tester, AppRoutes.userSelection);
    await pumpSteps(tester);

    await tester.ensureVisible(find.text('معلم/ة'));
    await tester.tap(find.text('معلم/ة'));
    await pumpSteps(tester, 16);

    expect(Get.currentRoute, AppRoutes.teacherLogin);
    expect(find.byType(TeacherLoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portal cards show the real linked parent name', (tester) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 'u1',
        name: 'أحمد سالم',
        grade: '1',
        parentIds: <String>['p1'],
        parentNames: <String>['أحمد علي'],
      ),
      student(id: 'u2', name: 'ليان علي', grade: '2'),
    ]);
    final TeacherController controller = TeacherController(
      classroomService: ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      ),
      teacher: mathTeacherProfile(),
    );
    Get.put<TeacherController>(controller);

    await pumpApp(tester, const TeacherPortalScreen());
    await pumpSteps(tester);

    expect(find.textContaining('ولي الأمر: أحمد علي'), findsOneWidget);
    expect(find.text('غير مرتبط بولي أمر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // (d2) Every math question is phrased in Arabic
  // ---------------------------------------------------------------------------

  test('all math questions across grades are in Arabic', () {
    final RegExp arabic = RegExp(r'[\u0600-\u06FF]');
    final RegExp latin = RegExp(r'[A-Za-z]');
    for (final String grade in <String>['grade_1', 'grade_2', 'grade_3']) {
      final List<QuizQuestion> quiz = GradeCurriculum.quizQuestionsFor(
        'math',
        grade,
      );
      final List<QuizQuestion> questions = <QuizQuestion>[
        ...quiz,
        for (final Homework homework in GradeCurriculum.homeworksForGrade(
          'math',
          grade,
        ))
          ...GradeCurriculum.questionsForActivity(homework.id, 'homework'),
        for (final Challenge challenge in GradeCurriculum.challengesForGrade(
          'math',
          grade,
        ))
          ...GradeCurriculum.questionsForActivity(challenge.id, 'challenge'),
      ];
      expect(questions, isNotEmpty, reason: grade);
      for (final QuizQuestion question in questions) {
        expect(
          arabic.hasMatch(question.question),
          isTrue,
          reason: '${question.id}: ${question.question}',
        );
        expect(
          latin.hasMatch(question.question),
          isFalse,
          reason: '${question.id}: ${question.question}',
        );
        for (final String option in question.options) {
          expect(
            latin.hasMatch(option),
            isFalse,
            reason: '${question.id} option: $option',
          );
        }
      }
      // Bare expressions gained an Arabic prompt.
      expect(
        questions.any((QuizQuestion q) => q.question.startsWith('ما ناتج')),
        isTrue,
        reason: '$grade wrapped prompts',
      );
    }
  });
}
