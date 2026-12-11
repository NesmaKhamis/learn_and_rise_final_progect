import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/widgets/animated_counter.dart';
import 'package:learn_and_rise_final_progect/core/widgets/entrance_animation.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/avatar_selection_screen/avatar_selection_screen.dart';
import 'package:learn_and_rise_final_progect/features/avatar_selection_screen/controller/avatar_selection_controller.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/controller/dashboard_controller.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/view/widgets/surprise_box_dialog.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for:
///  * Surprise Box: real persisted daily reward + animated dialog states
///  * Purposeful animations render (entrance/counters) without errors
///  * «تغيير الشخصية» from «حسابي» navigates to avatar selection and syncs
///  * Parent gate: no demo-PIN hint, no email sign-in flow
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

  Future<void> pumpRoutedProfile(WidgetTester tester) async {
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
            home: const ProfileScreen(),
            getPages: AppPages.routes,
          );
        },
      ),
    );
    await tester.pump();
  }

  // ---------------------------------------------------------------------------
  // Surprise Box: real persisted reward
  // ---------------------------------------------------------------------------

  test('surprise box awards once per day and persists per student', () async {
    await service.establishStudentSession(
      studentId: 'student-surprise',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_2',
    );

    expect(service.hasClaimedSurpriseBoxToday, isFalse);
    expect(service.totalStars.value, 0);
    expect(service.totalPoints.value, 0);

    // First claim: real points + stars land in the shared totals.
    expect(await service.claimSurpriseBox(), isTrue);
    expect(service.hasClaimedSurpriseBoxToday, isTrue);
    expect(service.totalStars.value, AppProgressService.surpriseBoxStars);
    expect(service.totalPoints.value, AppProgressService.surpriseBoxPoints);
    expect(
      service.earnedStarsForActivity(
        'surprise_box:${DateTime.now().toString().substring(0, 10)}',
      ),
      AppProgressService.surpriseBoxStars,
    );

    // Same-day claim is a no-op (cooldown).
    expect(await service.claimSurpriseBox(), isFalse);
    expect(service.totalStars.value, AppProgressService.surpriseBoxStars);
    expect(service.totalPoints.value, AppProgressService.surpriseBoxPoints);

    // Persists across logout + re-login for the same student.
    await service.signOutSession();
    await service.establishStudentSession(
      studentId: 'student-surprise',
      name: 'ليان خالد',
      code: '7788',
    );
    expect(service.hasClaimedSurpriseBoxToday, isTrue);
    expect(await service.claimSurpriseBox(), isFalse);
    expect(service.totalStars.value, AppProgressService.surpriseBoxStars);

    // A different student has their own cooldown.
    await service.establishStudentSession(
      studentId: 'student-other',
      name: 'عمر أحمد',
      code: '1111',
    );
    expect(service.hasClaimedSurpriseBoxToday, isFalse);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    expect(
      prefs.getString('surprise_box_last_claim_day_student-surprise'),
      today,
    );
  });

  testWidgets('dashboard controller claims the real reward once', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-dash-claim',
      name: 'سارة أحمد',
      code: '4321',
      level: 'grade_1',
    );

    await pumpHome(tester, const DashboardScreen());
    await pumpSteps(tester, 10);

    // The dashboard now uses the shared entrance/counter animations.
    expect(find.byType(EntranceAnimation), findsWidgets);
    expect(find.byType(AnimatedCounter), findsWidgets);
    expect(find.text('صندوق المفاجآت'), findsOneWidget);
    expect(find.text('مكافأة يومية'), findsOneWidget);

    final DashboardController controller = Get.find<DashboardController>();
    expect(controller.rewardClaimed.value, isFalse);

    expect(await controller.claimDailyReward(), isTrue);
    await pumpSteps(tester, 10);
    expect(controller.rewardClaimed.value, isTrue);
    expect(controller.displayedStars, AppProgressService.surpriseBoxStars);
    expect(service.totalStars.value, AppProgressService.surpriseBoxStars);
    expect(find.text('حصلت على مكافأتك'), findsOneWidget);

    // Second claim through the controller is blocked by the cooldown.
    expect(await controller.claimDailyReward(), isFalse);
    expect(service.totalStars.value, AppProgressService.surpriseBoxStars);
    expect(tester.takeException(), isNull);
  });

  testWidgets('surprise dialog animates closed -> burst -> reward card', (
    tester,
  ) async {
    int claimCalls = 0;

    await pumpHome(
      tester,
      Scaffold(
        body: SurpriseBoxDialog(
          onClaim: () async {
            claimCalls++;
            return true;
          },
        ),
      ),
    );
    await pumpSteps(tester, 5);

    // Closed state: idle box + open action, no reward yet.
    expect(find.text('افتح الصندوق'), findsOneWidget);
    expect(find.textContaining('+10 نجمة'), findsNothing);
    expect(claimCalls, 0);

    await tester.tap(find.text('افتح الصندوق'));
    await tester.pump(const Duration(milliseconds: 300));
    // Opening state: sparkles/code path running, claim fires at burst.
    expect(find.text('جارٍ الفتح...'), findsOneWidget);

    await pumpSteps(tester, 15);

    // Revealed state: reward card + exactly one claim.
    expect(find.textContaining('+10 نجمة'), findsOneWidget);
    expect(find.textContaining('+50 نقطة'), findsOneWidget);
    expect(find.text('رائع يا بطل!'), findsOneWidget);
    expect(claimCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('surprise dialog already-claimed state grants nothing', (
    tester,
  ) async {
    int claimCalls = 0;

    await pumpHome(
      tester,
      Scaffold(
        body: SurpriseBoxDialog(
          alreadyClaimed: true,
          onClaim: () async {
            claimCalls++;
            return false;
          },
        ),
      ),
    );
    await pumpSteps(tester, 5);

    expect(find.textContaining('عُد غداً لمفاجأة جديدة'), findsOneWidget);
    expect(find.text('حسناً'), findsOneWidget);
    expect(find.textContaining('+10 نجمة'), findsNothing);
    expect(claimCalls, 0);
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------------------
  // Profile: change character («تغيير الشخصية»)
  // ---------------------------------------------------------------------------

  testWidgets('profile change-character navigates and syncs everywhere', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-profile-avatar',
      name: 'عمر أحمد',
      code: '9999',
      level: 'grade_2',
      avatarPath: 'assets/images/A1.png',
    );

    await pumpRoutedProfile(tester);
    await pumpSteps(tester, 10);
    expect(find.text('تغيير الشخصية'), findsOneWidget);
    expect(find.image(const AssetImage('assets/images/A1.png')), findsWidgets);

    await tester.ensureVisible(find.text('تغيير الشخصية'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('تغيير الشخصية'));
    await pumpSteps(tester, 15);

    // Avatar selection screen opened in manual mode.
    expect(find.byType(AvatarSelectionScreen), findsOneWidget);
    expect(find.text('اختر رفيقك'), findsOneWidget);
    expect(Get.currentRoute, AppRoutes.avatarSelection);

    // No companion first names anywhere in the picker; the preview shows
    // only the selected companion's title (A1 is currently selected).
    for (final String name in <String>[
      'ليث',
      'نور',
      'آدم',
      'سلمى',
      'يوسف',
      'مريم',
    ]) {
      expect(find.text(name), findsNothing, reason: 'name label: $name');
    }
    expect(find.text('مستكشف الكتب'), findsOneWidget);

    // Pick a different companion by its (nameless) avatar image (A2) —
    // the preview title transitions to that companion's title.
    await tester.ensureVisible(
      find.image(const AssetImage('assets/images/A2.png')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.image(const AssetImage('assets/images/A2.png')));
    await pumpSteps(tester, 10);
    expect(find.text('نجمة الرياضيات'), findsOneWidget);
    expect(find.text('مستكشف الكتب'), findsNothing);
    await tester.ensureVisible(find.text('انطلق مع رفيقك'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('انطلق مع رفيقك'));
    await pumpSteps(tester, 20);

    // Back on Profile with the new character applied everywhere.
    expect(service.sessionAvatar.value, 'assets/images/A2.png');
    expect(Get.currentRoute, isNot(AppRoutes.avatarSelection));
    expect(find.text('تغيير الشخصية'), findsOneWidget);
    expect(find.image(const AssetImage('assets/images/A2.png')), findsWidgets);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('student_session_avatar'), 'assets/images/A2.png');
    expect(tester.takeException(), isNull);
  });

  test('companion options carry titles only (no personal names)', () {
    final List<String> titles = AvatarSelectionController.avatars
        .map((AvatarOption option) => option.title)
        .toList();
    expect(titles, <String>[
      'مستكشف الكتب',
      'نجمة الرياضيات',
      'بطل العلوم',
      'صديقة الحروف',
      'فارس الأرقام',
      'ملكة الإبداع',
    ]);
    const List<String> removedNames = <String>[
      'ليث',
      'نور',
      'آدم',
      'سلمى',
      'يوسف',
      'مريم',
    ];
    for (final String name in removedNames) {
      expect(titles, isNot(contains(name)));
    }
  });

  // ---------------------------------------------------------------------------
  // Parent gate cleanup
  // ---------------------------------------------------------------------------

  testWidgets('parent gate has no demo hint and no email sign-in', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (BuildContext context, Widget? screenUtilChild) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            initialRoute: AppRoutes.parentGate,
            getPages: AppPages.routes,
          );
        },
      ),
    );
    await pumpSteps(tester, 10);

    expect(find.text('تحقق من هوية ولي الأمر'), findsOneWidget);

    // Demo-code hint removed.
    expect(find.textContaining('رمز التجربة'), findsNothing);
    expect(find.text('1234'), findsNothing);

    // Email sign-in option/flow removed.
    expect(find.text('الدخول بالبريد الإلكتروني'), findsNothing);
    expect(find.textContaining('البريد الإلكتروني'), findsNothing);
    expect(find.textContaining('parent@example.com'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    // PIN entry still works end-to-end (1234 unlocks the dashboard).
    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await pumpSteps(tester, 10);
    expect(find.text('مرحباً بك في لوحة متابعة ولي الأمر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
