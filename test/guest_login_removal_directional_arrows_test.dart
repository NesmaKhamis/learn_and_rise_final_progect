import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/widgets/app_arrow.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/student_login/view/student_login_screen.dart';
import 'package:learn_and_rise_final_progect/features/user_selection/view/user_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for the guest-login removal and the unified, locale-aware
/// directional arrows:
///
///  * neither onboarding screen offers a guest/visitor entry point
///  * a stale anonymous session from an older build is cleared on restore
///  * back arrows point toward the reading start and forward/next arrows
///    point toward the reading end in both RTL and LTR
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final AppProgressService service = AppProgressService.instance;

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await service.clear();
  });

  tearDown(Get.reset);

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget child, {
    TextDirection textDirection = TextDirection.rtl,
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
            textDirection: textDirection,
            home: child,
          );
        },
      ),
    );
    await tester.pump();
  }

  test('directional icons mirror correctly in RTL and LTR', () {
    expect(
      AppArrows.iconForDirection(
        TextDirection.rtl,
        direction: AppArrowDirection.back,
      ),
      Icons.arrow_forward_rounded,
    );
    expect(
      AppArrows.iconForDirection(
        TextDirection.rtl,
        direction: AppArrowDirection.forward,
      ),
      Icons.arrow_back_rounded,
    );
    expect(
      AppArrows.iconForDirection(
        TextDirection.ltr,
        direction: AppArrowDirection.back,
      ),
      Icons.arrow_back_rounded,
    );
    expect(
      AppArrows.iconForDirection(
        TextDirection.ltr,
        direction: AppArrowDirection.forward,
      ),
      Icons.arrow_forward_rounded,
    );
  });

  testWidgets('AppArrowIcon follows the ambient Directionality', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppArrowIcon(direction: AppArrowDirection.back),
            AppArrowIcon(direction: AppArrowDirection.forward),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppArrowIcon(direction: AppArrowDirection.back),
            AppArrowIcon(direction: AppArrowDirection.forward),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });

  testWidgets('user selection has no guest entry and arrows follow RTL', (
    tester,
  ) async {
    await pumpScreen(tester, const UserSelectionScreen());

    expect(find.text('الدخول كضيف'), findsNothing);
    expect(find.textContaining('ضيف'), findsNothing);
    expect(find.text('طالب/ة'), findsOneWidget);
    expect(find.text('ولي أمر'), findsOneWidget);
    expect(find.text('معلم/ة'), findsOneWidget);

    // Every role card (student, parent, teacher) uses a forward CTA in RTL,
    // so all of them point left.
    expect(find.byIcon(Icons.arrow_back_rounded), findsNWidgets(6));
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
  });

  testWidgets('user selection forward arrows point right in LTR', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const UserSelectionScreen(),
      textDirection: TextDirection.ltr,
    );

    expect(find.byIcon(Icons.arrow_forward_rounded), findsNWidgets(6));
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
  });

  testWidgets('login has no guest entry and its back arrow follows RTL', (
    tester,
  ) async {
    await pumpScreen(tester, const StudentLoginScreen());

    expect(find.textContaining('زائر'), findsNothing);
    expect(find.textContaining('ضيف'), findsNothing);
    expect(find.text('هيا بنا!'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    // Back points toward the reading start: right in RTL.
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });

  test('legacy anonymous session is cleared on restore', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'student_session_id': 'guest_user',
      'student_session_name': 'بطلنا الضيف',
      'student_session_level': 'grade_1',
      'student_selected_grade_guest_user': 'grade_1',
      'student_grade_selection_completed_guest_user': true,
    });

    await service.restoreSession();

    expect(service.hasRealStudentSession, isFalse);
    expect(service.sessionStudentId, isNull);
    expect(service.hasCompletedGradeSelection, isFalse);
    expect(service.effectiveUserId, isNull);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_session_id'), isNull);
    expect(prefs.getString('student_session_level'), isNull);
    expect(prefs.getString('student_selected_grade_guest_user'), isNull);
  });
}
