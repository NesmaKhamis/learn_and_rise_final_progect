import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Smoke test for the complete parent ecosystem: gate PIN -> dashboard ->
/// child progress -> reports -> controls -> schedules -> notifications.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpParentApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      // Mirrors MyApp in lib/main.dart (ScreenUtilInit is required because
      // AppTheme.parentTheme uses .sp units).
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            fallbackLocale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            textDirection: TextDirection.rtl,
            initialRoute: AppRoutes.parentGate,
            getPages: AppPages.routes,
          );
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('parent gate PIN unlocks the dashboard', (tester) async {
    await pumpParentApp(tester);

    expect(find.text('تحقق من هوية ولي الأمر'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }

    expect(find.text('مرحباً بك في لوحة متابعة ولي الأمر'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom nav switches between the four parent tabs', (
    tester,
  ) async {
    await pumpParentApp(tester);

    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }

    // Tab 2: child progress — metrics are derived from real recorded
    // activity, so with none yet the ring shows the clean zero state.
    await tester.tap(find.text('المتابعة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0%'), findsWidgets);
    expect(find.text('هذا الأسبوع'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tab 3: subject reports
    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();
    expect(find.text('معدل الأداء العام'), findsOneWidget);
    expect(find.text('اللغة العربية'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Tab 4: controls with children profiles + screen-time slider
    await tester.tap(find.text('التحكم'));
    await tester.pumpAndSettle();
    expect(find.text('الأبناء المرتبطون'), findsOneWidget);
    expect(find.text('إضافة طفل جديد'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('schedules and notifications open from the dashboard', (
    tester,
  ) async {
    await pumpParentApp(tester);

    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }

    // Schedules are reachable from the app-bar calendar action (the old
    // quick-access grid was intentionally removed from the dashboard).
    await tester.tap(find.byIcon(Icons.calendar_month_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('إضافة مهمة'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Back to the dashboard, then open notifications via the bell.
    Get.back();
    await tester.pumpAndSettle();
    await tester.tap(
      find.byIcon(Icons.notifications_none_rounded),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    // No mock notification data: the clean empty state is shown instead.
    expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
    expect(find.text('تحديد الكل كمقروء'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('parent can add a task from the schedules dialog', (
    tester,
  ) async {
    await pumpParentApp(tester);

    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }

    final Finder schedulesIcon = find
        .byIcon(Icons.calendar_month_rounded)
        .first;
    await tester.tap(schedulesIcon);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة مهمة').first);
    await tester.pumpAndSettle();
    expect(find.text('إضافة مهمة / تذكير للطفل'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'مراجعة إضافية');
    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة إضافية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('parent can add a child from the controls screen', (
    tester,
  ) async {
    await pumpParentApp(tester);

    for (final String digit in <String>['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('التحكم'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة طفل جديد'));
    await tester.pumpAndSettle();
    expect(find.text('إنشاء الحساب'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'عمر أحمد');
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('عمر أحمد'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
