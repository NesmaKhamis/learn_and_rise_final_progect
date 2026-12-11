import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/widgets/success_celebration.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/classroom_repository.dart';
import 'package:learn_and_rise_final_progect/data/services/classroom_service.dart';
import 'package:learn_and_rise_final_progect/data/services/parent_session.dart';
import 'package:learn_and_rise_final_progect/features/parent/controllers/parent_controller.dart';
import 'package:learn_and_rise_final_progect/features/parent/models/parent_models.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_notifications_screen.dart';
import 'package:learn_and_rise_final_progect/features/teacher/controllers/teacher_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Covers the unified student–parent–teacher ecosystem:
///  * multi-child linking/creation and the dashboard switcher
///  * teacher grade filtering, search and real note dispatch
///  * real subject-tagged notifications with no mock data
///  * accessibility-aware success animation widgets
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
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
    String linkCode = '',
    List<String> parentIds = const <String>[],
    List<String> parentNames = const <String>[],
  }) {
    return StudentModel(
      studentId: id,
      fullName: name,
      username: 'user_$id',
      loginCode: '1111',
      grade: grade,
      parentLinkCode: linkCode,
      parentIds: parentIds,
      parentNames: parentNames,
    );
  }

  testWidgets('parent links and creates children, then switches between them', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedStudents(<StudentModel>[
      student(
        id: 's1',
        name: 'ليان خالد',
        grade: '3',
        linkCode: 'LR-1001',
        parentIds: <String>['parent-1'],
        parentNames: <String>['أم ليان'],
      ),
      student(id: 's2', name: 'عمر أحمد', grade: '1', linkCode: 'LR-2002'),
    ]);
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    final ParentController controller = ParentController(
      classroomService: service,
      parentSession: ParentSession(parentId: 'parent-1', parentName: 'أم ليان'),
    );
    Get.put<ParentController>(controller);
    await pumpSteps(tester);

    // The Firestore-backed stream yields the already-linked child.
    expect(controller.children.any((c) => c.name == 'ليان خالد'), isTrue);

    // Linking a second child by family code adds it to the switcher.
    final linkResult = await controller.linkChildByCode('LR-2002');
    await pumpSteps(tester);
    expect(linkResult.isSuccess, isTrue);
    expect(controller.children.any((c) => c.name == 'عمر أحمد'), isTrue);

    // Switching updates the active child context.
    final int omrIndex = controller.children.indexWhere(
      (c) => c.name == 'عمر أحمد',
    );
    controller.selectChild(omrIndex);
    expect(controller.activeChild.name, 'عمر أحمد');

    // Creating a brand-new child generates credentials + a family code.
    final createResult = await controller.createChild(
      name: 'سارة علي',
      grade: '2',
    );
    await pumpSteps(tester);
    expect(createResult.isSuccess, isTrue);
    final ParentChild view = createResult.child!;
    expect(view.username, isNotEmpty);
    expect(view.loginCode, isNotEmpty);
    expect(view.parentLinkCode, startsWith('LR-'));
    expect(controller.children.any((c) => c.name == 'سارة علي'), isTrue);
  });

  testWidgets(
    'teacher filters by grade, searches parents and dispatches notes',
    (tester) async {
      final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
      memory.seedStudents(<StudentModel>[
        student(
          id: 's1',
          name: 'ليان خالد',
          grade: '1',
          parentIds: <String>['p1'],
          parentNames: <String>['أم ليان'],
        ),
        student(
          id: 's2',
          name: 'عمر أحمد',
          grade: '2',
          parentIds: <String>['p2'],
          parentNames: <String>['أبو عمر'],
        ),
        student(
          id: 's3',
          name: 'سارة علي',
          grade: '3',
          parentIds: <String>['p3'],
          parentNames: <String>['أم سارة'],
        ),
      ]);
      final ClassroomService service = ClassroomService(
        repository: memory,
        fallbackRepository: memory,
      );
      final TeacherController controller = TeacherController(
        classroomService: service,
        // Authenticated teacher (injected profile) — note dispatch is
        // role-guarded and requires an authenticated teacher.
        teacher: const TeacherModel(
          teacherId: 'teacher-arabic',
          teacherName: 'أ. سارة',
          subject: 'arabic',
          gradeNumbers: <String>['1', '2', '3'],
          teacherCode: 'T-ARAB-01',
          passcode: '1357',
        ),
      );
      Get.put<TeacherController>(controller);
      await pumpSteps(tester);

      expect(controller.students, hasLength(3));

      // Grade filter.
      controller.setGrade(1);
      expect(controller.filteredStudents.map((s) => s.fullName), <String>[
        'ليان خالد',
      ]);

      // Live parent-name search.
      controller.setGrade(0);
      controller.setSearch('أبو عمر');
      expect(controller.filteredStudents.map((s) => s.fullName), <String>[
        'عمر أحمد',
      ]);

      // Bulk note to a whole grade reaches every linked parent.
      controller.setSearch('');
      controller.setGrade(2);
      final int sent = await controller.sendNoteToGrade(
        'أداء ممتاز في القراءة',
      );
      expect(sent, 1);
      expect(memory.notifications, hasLength(1));
      final AppNotificationModel note = memory.notifications.single;
      expect(note.studentId, 's2');
      expect(note.parentIds, contains('p2'));
      expect(note.teacherName, controller.teacher.teacherName);
      expect(note.subject, 'arabic');
      expect(note.isRead, isFalse);

      // Single-student note.
      controller.setGrade(0);
      await controller.sendNoteToStudent(
        controller.students.firstWhere((s) => s.studentId == 's1'),
        'واصلي التقدم',
      );
      expect(memory.notifications, hasLength(2));
      expect(
        memory.notifications.map((n) => n.parentIds).expand((p) => p),
        contains('p1'),
      );
    },
  );

  testWidgets('notifications screen renders real subject-tagged notes only', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    memory.seedNotifications(<AppNotificationModel>[
      AppNotificationModel(
        id: 'note-real',
        studentId: 's1',
        parentIds: const <String>['parent-1'],
        studentName: 'ليان خالد',
        grade: '1',
        subject: 'math',
        teacherName: 'أ. سارة',
        title: 'ملاحظة من أ. سارة',
        message: 'أداء رائع في درس الكسور.',
        createdAt: DateTime.now(),
      ),
    ]);
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    final ParentController controller = ParentController(
      classroomService: service,
      parentSession: ParentSession(parentId: 'parent-1'),
    );
    Get.put<ParentController>(controller);
    await pumpSteps(tester);

    expect(controller.notifications, hasLength(1));
    expect(controller.notifications.single.subjectLabel, 'الرياضيات');
    expect(controller.notifications.single.teacherName, 'أ. سارة');
    expect(controller.notifications.single.childName, 'ليان خالد');
    // No mock notification ids/titles leak through.
    expect(
      controller.notifications.any(
        (n) => n.id.startsWith('note-') && n.title.contains('المعلمة'),
      ),
      isFalse,
    );

    await pumpSimpleApp(tester, const ParentNotificationsScreen());
    expect(find.text('ملاحظة من أ. سارة'), findsOneWidget);
    expect(find.text('الرياضيات'), findsOneWidget);
    expect(find.text('ليان خالد'), findsOneWidget);
    expect(find.text('أ. سارة'), findsOneWidget);
    expect(find.text('لا توجد إشعارات بعد'), findsNothing);

    // Marking read updates the local state reactively.
    controller.toggleNotificationRead('note-real');
    await pumpSteps(tester);
    expect(controller.notifications.single.isRead, isTrue);
  });

  testWidgets('notifications empty state has no mock insight card', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    Get.put<ParentController>(
      ParentController(
        classroomService: service,
        parentSession: ParentSession(parentId: 'parent-1'),
      ),
    );

    await pumpSimpleApp(tester, const ParentNotificationsScreen());
    await pumpSteps(tester);

    expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
    expect(find.text('ملاحظة مهمة من المعلمة'), findsNothing);
    expect(find.text('عرض التوصيات وخطة المتابعة'), findsNothing);
  });

  testWidgets('dashboard shows the child switcher and no quick-access grid', (
    tester,
  ) async {
    final InMemoryClassroomRepository memory = InMemoryClassroomRepository();
    final ClassroomService service = ClassroomService(
      repository: memory,
      fallbackRepository: memory,
    );
    Get.put<ParentController>(
      ParentController(
        classroomService: service,
        parentSession: ParentSession(parentId: 'parent-1'),
      ),
    );

    await pumpSimpleApp(tester, const ParentDashboardScreen());
    await pumpSteps(tester);

    expect(find.text('الوصول السريع'), findsNothing);
    expect(find.text('إضافة طفل'), findsOneWidget);
    expect(find.text('لوحة ولي الأمر'), findsOneWidget);
  });

  testWidgets('success animation widgets respect reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                SuccessCelebration(message: 'تمت العملية'),
                SuccessBanner(title: 'تم الإرسال', subtitle: 'إلى ولي الأمر'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('تمت العملية'), findsOneWidget);
    expect(find.text('تم الإرسال'), findsOneWidget);
    expect(find.text('إلى ولي الأمر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// Minimal RTL app shell used by the standalone parent-screen tests.
Future<void> pumpSimpleApp(WidgetTester tester, Widget screen) async {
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
