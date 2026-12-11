import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/widgets/child_bottom_nav.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/features/challenges/view/challenges_screen.dart';
import 'package:learn_and_rise_final_progect/features/drawing_screen/drawing_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_quiz/view/math_quiz_secreen.dart';
import 'package:learn_and_rise_final_progect/features/word_challenge/view/word_challenge_screen.dart';
import 'package:learn_and_rise_final_progect/routes/app_pages.dart';
import 'package:learn_and_rise_final_progect/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Batch-5 polish verification: quiz feedback flow, word-challenge progress,
/// child bottom-nav selection, drawing canvas, and the full onboarding chain
/// Splash -> Welcome -> UserSelection -> Student & Parent flows.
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

  /// Advances fake time in small steps so route transitions/animations
  /// driven by tickers actually complete (a single large pump does not).
  Future<void> pumpSteps(WidgetTester tester, [int times = 10]) async {
    for (int i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpShell(
    WidgetTester tester, {
    required Widget child,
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
            fallbackLocale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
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

  const Subject subject = Subject(
    id: 'math',
    title: 'الرياضيات',
    description: '',
    grade: '',
    order: 2,
    isActive: true,
  );

  QuizQuestion question(
    String id,
    String text,
    String correct, {
    List<String> options = const <String>['٣', '٥', '٧', '٩'],
  }) {
    return QuizQuestion(
      id: id,
      subjectId: 'math',
      parentId: 'act-1',
      parentType: 'quiz',
      question: text,
      options: options,
      correctAnswer: correct,
      type: 'multiple_choice',
    );
  }

  testWidgets('math quiz shows correct/incorrect feedback after checking', (
    tester,
  ) async {
    final SolveActivity activity = SolveActivity(
      id: 'act-1',
      title: 'اختبار',
      description: '',
      type: SolveActivityType.quiz,
      questions: <QuizQuestion>[
        question('q1', 'ما هو ناتج ٢ + ٣؟', '٥'),
        question(
          'q2',
          'ما هو ناتج ٧ × ٢؟',
          '١٤',
          options: const <String>['١٢', '١٤', '١٦', '١٨'],
        ),
      ],
      pointsReward: 100,
      starsReward: 3,
    );

    await pumpShell(
      tester,
      child: MathQuizApp(
        args: SolveFlowArgs(subject: subject, activity: activity),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ما هو ناتج ٢ + ٣؟'), findsOneWidget);
    expect(find.text('السؤال 1 من 2'), findsOneWidget);

    // Pick the wrong answer (٣) and check it.
    await tester.tap(find.text('٣'));
    await tester.pump();
    await tester.tap(find.text('تحقق وانتقل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('ليست الإجابة الصحيحة'), findsOneWidget);
    expect(find.byIcon(Icons.cancel_rounded), findsWidgets);
    expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
    expect(tester.takeException(), isNull);

    // Advance to the second question: feedback clears.
    await tester.tap(find.text('السؤال التالي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ما هو ناتج ٧ × ٢؟'), findsOneWidget);
    expect(find.textContaining('ليست الإجابة الصحيحة'), findsNothing);

    // Pick the correct answer and check it.
    await tester.tap(find.text('١٤'));
    await tester.pump();
    await tester.tap(find.text('تحقق من الإجابة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('إجابة صحيحة! أحسنت يا بطل'), findsOneWidget);
    expect(find.textContaining('ليست الإجابة الصحيحة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('word challenge shows progress and accepts dragged letters', (
    tester,
  ) async {
    await pumpShell(tester, child: const WordChallengeScreen());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('كوّن أكبر عدد من الكلمات'), findsOneWidget);
    expect(find.textContaining('كوّنت ٠ من ٦ كلمات'), findsOneWidget);
    expect(find.text('إنهاء الواجب'), findsOneWidget);

    // Drag two letters into the first wagon to complete a word.
    for (final String letter in <String>['س', 'ا']) {
      final Finder letterFinder = find.text(letter).first;
      final Finder wagon = find.byType(DragTarget<String>).first;
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(letterFinder),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(wagon));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.textContaining('كوّنت ١ من ٦ كلمات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('child bottom nav highlights the selected tab', (tester) async {
    final List<int> selected = <int>[];

    await pumpShell(
      tester,
      child: Scaffold(
        bottomNavigationBar: ChildBottomNav(
          currentIndex: 1,
          onTabSelected: selected.add,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('التحديات'), findsOneWidget);
    expect(find.text('إنجازاتي'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    final Text selectedLabel = tester.widget<Text>(find.text('التحديات'));
    expect(selectedLabel.style?.color, ChildColors.primaryOrange);

    await tester.tap(find.text('الرئيسية'));
    await tester.pump();
    await tester.tap(find.text('إنجازاتي'));
    await tester.pump();
    expect(selected, <int>[0, 2]);
  });

  testWidgets('challenges subjects view shows nav and empty state', (
    tester,
  ) async {
    // No Firebase app in tests: the subjects query falls back to the local
    // cache (empty) and the screen shows its clean empty state.
    await pumpShell(tester, child: const ChallengesScreen());
    await pumpSteps(tester, 20);

    expect(find.text('لا توجد تحديات متاحة حالياً.'), findsOneWidget);
    expect(find.text('التحديات'), findsOneWidget);
    final Text selectedLabel = tester.widget<Text>(find.text('التحديات'));
    expect(selectedLabel.style?.color, ChildColors.primaryOrange);
  });

  testWidgets('drawing screen renders the canvas and color tools', (
    tester,
  ) async {
    await pumpShell(tester, child: const DrawingScreen());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('مرسم الأبطال'), findsOneWidget);
    expect(find.textContaining('مسح'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash -> welcome -> user selection -> student & parent', (
    tester,
  ) async {
    await pumpShell(tester, child: const SizedBox.shrink(), useRoutes: true);

    // Splash stays visible for 6 seconds, then auto-advances (session
    // restore happens async after the display duration).
    await tester.pump(const Duration(seconds: 10));
    await pumpSteps(tester, 10);
    expect(
      find.textContaining('أهلاً بك في عالم التعلم والمرح'),
      findsOneWidget,
    );

    // Welcome -> user selection (button sits below the fold at this size).
    await tester.ensureVisible(find.text('هيا نبدأ'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('هيا نبدأ'));
    await pumpSteps(tester);
    expect(find.text('من سيستخدم التطبيق اليوم؟'), findsOneWidget);

    // Parent flow -> gate.
    await tester.tap(find.text('ولي أمر'));
    await pumpSteps(tester);
    expect(find.text('تحقق من هوية ولي الأمر'), findsOneWidget);

    // Back to selection (gate's explicit escape hatch), then student flow.
    await tester.ensureVisible(find.text('العودة لاختيار الحساب'));
    await tester.tap(find.text('العودة لاختيار الحساب'));
    await pumpSteps(tester);
    expect(find.text('من سيستخدم التطبيق اليوم؟'), findsOneWidget);

    await tester.tap(find.text('طالب/ة'));
    await pumpSteps(tester);
    expect(find.text('سجّل دخولك يا بطل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
