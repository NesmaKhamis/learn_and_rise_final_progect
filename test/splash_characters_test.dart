import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/constants/app_images.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/features/splash/splash_sound_hook.dart';
import 'package:learn_and_rise_final_progect/features/splash/view/splsh_screen.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verification for the living splash scene:
///  * `splash_characters.png` + `splash_characters_joy.png` are the main
///    visuals (registered in pubspec), blended with no character overlays
///  * magical intro burst runs, frames alternate every ~500ms cleanly
///  * responsive at small (SM A145P-class) and standard viewport sizes
///  * existing splash routing/timing is preserved (Welcome / HomeShell)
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

  Future<void> pumpSplash(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool useRoutes = false,
  }) async {
    tester.view.physicalSize = size;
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
            home: useRoutes ? null : const SplashScreen(),
          );
        },
      ),
    );
    await tester.pump();
  }

  test('splash characters asset is registered in pubspec', () {
    expect(
      AppImagesConstants.splashCharacters,
      'assets/images/splash_characters.png',
    );
    expect(AppImagesConstants.splashImg, 'assets/images/splash_characters.png');
    expect(
      AppImagesConstants.splashCharactersJoy,
      'assets/images/splash_characters_joy.png',
    );
    expect(File('assets/images/splash_characters.png').existsSync(), isTrue);
    expect(
      File('assets/images/splash_characters_joy.png').existsSync(),
      isTrue,
    );

    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('assets/images/'));
  });

  testWidgets('splash renders characters scene with living overlays', (
    tester,
  ) async {
    // Routed app so the 6s splash timer navigates cleanly at the end;
    // overlay assertions run while still on the splash route (< 6s).
    await pumpSplash(tester, useRoutes: true);
    await pumpSteps(tester, 10);

    // Main visual is the new characters artwork (not the old splash.png).
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharacters)),
      findsWidgets,
    );
    expect(
      find.image(const AssetImage('assets/images/splash.png')),
      findsNothing,
    );

    // No programmatic hand/arm/eye overlays are drawn over the artwork:
    // character motion comes only from blending the two clean frames.
    expect(
      find.byKey(const ValueKey<String>('splash-blink-boy-left')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('splash-blink-girl-left')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('splash-arm-boy')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('splash-arm-girl-left')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('splash-arm-girl-right')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('splash-smile-boy')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('splash-smile-girl')),
      findsNothing,
    );
    expect(find.byType(AnimatedSwitcher), findsWidgets);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.textContaining('نُجهّز لك عالماً'), findsOneWidget);
    // Magical intro layer is painting; joy frame not shown yet.
    expect(
      find.byKey(const ValueKey<String>('splash-magic-burst')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharactersJoy)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    // Burst reveal at ~1.8s, Frame 1 from 2.0s-2.5s: normal artwork
    // cross-faded in (still < 6s total).
    await tester.pump(const Duration(milliseconds: 1200));
    expect(Get.currentRoute, AppRoutes.splash);
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharacters)),
      findsWidgets,
    );
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharactersJoy)),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('splash-arm-boy')), findsNothing);
    expect(tester.takeException(), isNull);

    // At 2.9s the joy frame has cross-faded in (its own closed eyes,
    // wide smiles, and raised arms in the artwork itself). Advance in
    // small frames so the 240ms cross-fade has settled by assertion.
    await pumpSteps(tester, 7);
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharactersJoy)),
      findsWidgets,
    );
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharacters)),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('splash-arm-boy')), findsNothing);
    expect(tester.takeException(), isNull);

    // And back to Frame 1 on the next beat (3.3s, cross-fade settled).
    await pumpSteps(tester, 4);
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharacters)),
      findsWidgets,
    );
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharactersJoy)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    // Advance past the total splash duration: routing completes cleanly.
    await tester.pump(SplashScreen.displayDuration);
    await pumpSteps(tester, 10);
    expect(Get.currentRoute, AppRoutes.welcome);
    expect(tester.takeException(), isNull);
  });

  test('splash sound hook completes safely without an audio plugin', () async {
    // No audio asset/plugin is bundled: the hook degrades to a haptic cue
    // and must never throw (also safe under the test binding).
    await SplashSoundHook.playWelcomeCue();
  });

  testWidgets('splash is responsive on a small mobile viewport', (
    tester,
  ) async {
    // SM A145P-class small viewport.
    await pumpSplash(tester, size: const Size(360, 640), useRoutes: true);
    await pumpSteps(tester, 15);

    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharacters)),
      findsWidgets,
    );
    expect(
      find.byKey(const ValueKey<String>('splash-magic-burst')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    // Falling back to a larger viewport re-layouts cleanly too, and
    // advancing past the splash timer leaves no pending timers.
    tester.view.physicalSize = const Size(430, 932);
    await pumpSteps(tester, 5);
    await tester.pump(SplashScreen.displayDuration);
    await pumpSteps(tester, 10);
    expect(Get.currentRoute, AppRoutes.welcome);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash routing preserved: signed-out lands on Welcome', (
    tester,
  ) async {
    await pumpSplash(tester, useRoutes: true);

    // The splash stays visible for the full 6 seconds (2s magical intro
    // + ~4s of alternating waving frames)...
    expect(SplashScreen.displayDuration, const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 3));
    await pumpSteps(tester, 15);
    expect(Get.currentRoute, AppRoutes.splash);
    // At ~4.5s the joy frame is the one showing.
    expect(
      find.image(const AssetImage(AppImagesConstants.splashCharactersJoy)),
      findsWidgets,
    );

    // ...and only then routes onward (never blocks/stuck).
    await tester.pump(SplashScreen.displayDuration);
    await pumpSteps(tester, 15);

    expect(Get.currentRoute, AppRoutes.welcome);
    expect(find.textContaining('أهلاً بك في عالم التعلم والمرح'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash routing preserved: returning student lands Home', (
    tester,
  ) async {
    await service.establishStudentSession(
      studentId: 'student-splash-home',
      name: 'ليان خالد',
      code: '7788',
      level: 'grade_3',
    );

    await pumpSplash(tester, useRoutes: true);
    // Still on splash before the 6-second display duration elapses.
    await tester.pump(const Duration(seconds: 3));
    await pumpSteps(tester, 15);
    expect(Get.currentRoute, AppRoutes.splash);

    await tester.pump(SplashScreen.displayDuration);
    await pumpSteps(tester, 15);

    expect(Get.currentRoute, AppRoutes.homeShell);
    expect(tester.takeException(), isNull);
  });
}
