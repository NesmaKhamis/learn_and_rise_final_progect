import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';
import 'package:learn_and_rise_final_progect/core/widgets/child_bottom_nav.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/features/achievements/view/achievements_screen.dart';
import 'package:learn_and_rise_final_progect/features/arabic_home_work/view/arabic_home_work_screen.dart';
import 'package:learn_and_rise_final_progect/features/avatar_selection_screen/avatar_selection_screen.dart';
import 'package:learn_and_rise_final_progect/features/challenge_success/view/challenge_success_screen.dart';
import 'package:learn_and_rise_final_progect/features/challenges/view/challenges_screen.dart';
import 'package:learn_and_rise_final_progect/features/character_selection/character_selection_screen.dart';
import 'package:learn_and_rise_final_progect/features/completion/view/completion_screen.dart';
import 'package:learn_and_rise_final_progect/features/dashboard_screen/dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/drawing_hub_screen/drawing_hub_screen.dart';
import 'package:learn_and_rise_final_progect/features/drawing_screen/drawing_screen.dart';
import 'package:learn_and_rise_final_progect/features/home/view/home_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons/view/lesson_video_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons_list/view/lesson_detail_screen.dart';
import 'package:learn_and_rise_final_progect/features/lessons_list/view/lessons_list_screen.dart';
import 'package:learn_and_rise_final_progect/features/level_selection/view/level_selection_screen.dart';
import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/list_of_homeworks_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_challenges/view/math_challenges_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_homework/view/math_homework.dart';
import 'package:learn_and_rise_final_progect/features/math_homework/view/math_homework_complete_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_homework/view/math_homework_detail_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_module/view/math_module_screen.dart';
import 'package:learn_and_rise_final_progect/features/math_quiz/view/math_quiz_secreen.dart';
import 'package:learn_and_rise_final_progect/features/my_drawings_screen/my_drawings_screen.dart';
import 'package:learn_and_rise_final_progect/features/my_profile/view/my_profile_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/bindings/parent_binding.dart';
import 'package:learn_and_rise_final_progect/features/parent/bindings/parent_gate_binding.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_child_progress_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_controls_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_dashboard_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_gate_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_notifications_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_reports_screen.dart';
import 'package:learn_and_rise_final_progect/features/parent/view/parent_schedules_screen.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';
import 'package:learn_and_rise_final_progect/features/splash/view/splsh_screen.dart';
import 'package:learn_and_rise_final_progect/features/student_login/view/student_login_screen.dart';
import 'package:learn_and_rise_final_progect/features/splash/view/welcome_screen.dart';
import 'package:learn_and_rise_final_progect/features/teacher/bindings/teacher_binding.dart';
import 'package:learn_and_rise_final_progect/features/teacher/bindings/teacher_login_binding.dart';
import 'package:learn_and_rise_final_progect/features/teacher/teacher_auth_middleware.dart';
import 'package:learn_and_rise_final_progect/features/teacher/view/teacher_login_screen.dart';
import 'package:learn_and_rise_final_progect/features/teacher/view/teacher_portal_screen.dart';
import 'package:learn_and_rise_final_progect/features/user_selection/view/user_selection_screen.dart';
import 'package:learn_and_rise_final_progect/features/word_challenge/view/word_challenge_screen.dart';

import 'app_routes.dart';

/// GetX route table for every screen in the app.
///
/// Screens that need data read it from [Get.arguments] so existing
/// `Navigator.pushNamed(..., arguments: ...)` calls keep working.
class AppPages {
  AppPages._();

  static const String initialRoute = AppRoutes.splash;

  static final List<GetPage<dynamic>> routes = <GetPage<dynamic>>[
    // -------------------------------------------------------------------------
    // Onboarding / auth
    // -------------------------------------------------------------------------
    GetPage<dynamic>(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage<dynamic>(
      name: AppRoutes.welcome,
      page: () => const WelcomeScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.userSelection,
      page: () => const UserSelectionScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.studentLogin,
      page: () => const StudentLoginScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.avatarSelection,
      page: () => const AvatarSelectionScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.characterSelection,
      page: () => const CharacterSelectionScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.levelSelection,
      page: () => const LevelSelectionScreen(),
    ),

    // -------------------------------------------------------------------------
    // Child shell / main tabs
    // -------------------------------------------------------------------------
    GetPage<dynamic>(
      name: AppRoutes.homeShell,
      page: () => const ChildShellScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.dashboard,
      page: () => const DashboardScreen(),
    ),
    GetPage<dynamic>(name: AppRoutes.home, page: () => const HomeScreen()),
    GetPage<dynamic>(
      name: AppRoutes.challenges,
      page: () => ChallengesScreen(subject: _subjectFrom(Get.arguments)),
    ),
    GetPage<dynamic>(
      name: AppRoutes.myDrawings,
      page: () => const MyDrawingsScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.achievements,
      page: () => const AchievementsScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.myProfile,
      page: () => const MyProfileScreen(),
    ),

    // -------------------------------------------------------------------------
    // Subject modules
    // -------------------------------------------------------------------------
    GetPage<dynamic>(
      name: AppRoutes.subjectModule,
      page: () => _withSubject(
        Get.arguments,
        title: 'الوحدة',
        builder: (Subject subject) => MathModuleScreen(subject: subject),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathModule,
      page: () => _withSubject(
        Get.arguments,
        title: 'الوحدة',
        builder: (Subject subject) => MathModuleScreen(subject: subject),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.lessons,
      page: () => _withSubject(
        Get.arguments,
        title: 'الدروس',
        builder: (Subject subject) => LessonsListScreen(subject: subject),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.lessonDetail,
      page: () {
        final Object? arguments = Get.arguments;
        if (arguments is LessonRouteArgs) {
          return LessonDetailScreen(
            subject: arguments.subject,
            lesson: arguments.lesson,
          );
        }
        return const _RouteArgumentsMissingScreen(
          title: 'الدرس',
          argumentType: 'LessonRouteArgs',
        );
      },
    ),
    GetPage<dynamic>(
      name: AppRoutes.lessonVideo,
      page: () {
        final Object? arguments = Get.arguments;
        if (arguments is LessonVideoArgs) {
          return LessonVideoScreen(args: arguments);
        }
        if (arguments is LessonRouteArgs) {
          return LessonVideoScreen(
            args: LessonVideoArgs(
              subject: arguments.subject,
              lesson: arguments.lesson,
              videoUrl: resolveLessonVideoUrl(
                lesson: arguments.lesson,
                subject: arguments.subject,
              ),
            ),
          );
        }
        return const _RouteArgumentsMissingScreen(
          title: 'مشاهدة الدرس',
          argumentType: 'LessonVideoArgs',
        );
      },
    ),
    GetPage<dynamic>(
      name: AppRoutes.homeworks,
      page: () => _withSubject(
        Get.arguments,
        title: 'الواجبات',
        builder: (Subject subject) => ListOfHomeworksScreen(subject: subject),
      ),
    ),

    // -------------------------------------------------------------------------
    // Activities / solving flows
    // -------------------------------------------------------------------------
    GetPage<dynamic>(
      name: AppRoutes.solveHomework,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'الواجب',
        builder: (SolveFlowArgs args) => MathQuizApp(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.solveChallenge,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'التحدي',
        builder: (SolveFlowArgs args) => MathQuizApp(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.solveQuiz,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'الاختبار',
        builder: (SolveFlowArgs args) => MathQuizApp(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathQuiz,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'اختبار الرياضيات',
        builder: (SolveFlowArgs args) => MathQuizApp(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathHomework,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'واجب الرياضيات',
        builder: (SolveFlowArgs args) => MathHomeworkScreen(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathHomeworkDetail,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'تفاصيل الواجب',
        builder: (SolveFlowArgs args) => MathHomeworkDetailScreen(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathHomeworkComplete,
      page: () =>
          MathHomeworkCompleteScreen(args: _solveArgsFrom(Get.arguments)),
    ),
    GetPage<dynamic>(
      name: AppRoutes.arabicHomework,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'واجب العربية',
        builder: (SolveFlowArgs args) => ArabicHomeWorkScreen(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mathChallenge,
      page: () => _withSolveArgs(
        Get.arguments,
        title: 'تحدي الرياضيات',
        builder: (SolveFlowArgs args) => MathChallengesScreen(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.wordChallenge,
      page: () => const WordChallengeScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.challengeSuccess,
      page: () => _withResultArgs(
        Get.arguments,
        title: 'نتيجة التحدي',
        builder: (SolveResultArgs args) => ChallengeSuccessScreen(args: args),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.completion,
      page: () => _withResultArgs(
        Get.arguments,
        title: 'النتيجة',
        builder: (SolveResultArgs args) => CompletionScreen(args: args),
      ),
    ),

    // -------------------------------------------------------------------------
    // Drawing
    // -------------------------------------------------------------------------
    GetPage<dynamic>(
      name: AppRoutes.drawingHub,
      page: () => const DrawingHubScreen(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.drawing,
      page: () {
        final Object? arguments = Get.arguments;
        if (arguments is Map) {
          return DrawingScreen(
            initialImageData: arguments['initialImageData'] as String?,
            drawingIndex: arguments['drawingIndex'] as int?,
            challengeImageUrl: arguments['challengeImageUrl'] as String?,
          );
        }
        if (arguments is String) {
          return DrawingScreen(challengeImageUrl: arguments);
        }
        return const DrawingScreen();
      },
    ),

    // -------------------------------------------------------------------------
    // Parent experience — a dedicated 7-screen ecosystem. The four-tab
    // screens (dashboard / child progress / reports / controls) share one
    // permanent [ParentController] via ParentBinding; notifications and
    // schedules are pushed sub-screens with a back button.
    // -------------------------------------------------------------------------
    // 1) Gate & login
    GetPage<dynamic>(
      name: AppRoutes.parentGate,
      page: () => const ParentGateScreen(),
      binding: ParentGateBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentLogin,
      page: () => const ParentGateScreen(),
      binding: ParentGateBinding(),
    ),
    // 2) Home dashboard
    GetPage<dynamic>(
      name: AppRoutes.parentDashboard,
      page: () => const ParentDashboardScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentShell,
      page: () => const ParentDashboardScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentHome,
      page: () => const ParentDashboardScreen(),
      binding: ParentBinding(),
    ),
    // 3) Child progress & performance
    GetPage<dynamic>(
      name: AppRoutes.parentChildProgress,
      page: () => const ParentChildProgressScreen(),
      binding: ParentBinding(),
    ),
    // 4) Subject analytics reports
    GetPage<dynamic>(
      name: AppRoutes.parentReports,
      page: () => const ParentReportsScreen(),
      binding: ParentBinding(),
    ),
    // 5) Notifications & teacher insights
    GetPage<dynamic>(
      name: AppRoutes.parentNotifications,
      page: () => const ParentNotificationsScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentMessages,
      page: () => const ParentNotificationsScreen(),
      binding: ParentBinding(),
    ),
    // 6) Schedules & assigned tasks
    GetPage<dynamic>(
      name: AppRoutes.parentSchedules,
      page: () => const ParentSchedulesScreen(),
      binding: ParentBinding(),
    ),
    // 7) Parental controls & children management
    GetPage<dynamic>(
      name: AppRoutes.parentControls,
      page: () => const ParentControlsScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentProfile,
      page: () => const ParentControlsScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentSettings,
      page: () => const ParentControlsScreen(),
      binding: ParentBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.parentAddChild,
      page: () => const ParentControlsScreen(),
      binding: ParentBinding(),
    ),

    // -------------------------------------------------------------------------
    // Teacher experience
    // -------------------------------------------------------------------------
    GetPage<dynamic>(
      name: AppRoutes.teacherLogin,
      page: () => const TeacherLoginScreen(),
      binding: TeacherLoginBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.teacherPortal,
      page: () => const TeacherPortalScreen(),
      binding: TeacherBinding(),
      middlewares: <GetMiddleware>[TeacherAuthMiddleware()],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Argument helpers
  // ---------------------------------------------------------------------------
  static Subject? _subjectFrom(Object? arguments) {
    if (arguments is SubjectRouteArgs) return arguments.subject;
    if (arguments is Subject) return arguments;
    return null;
  }

  static SolveFlowArgs? _solveArgsFrom(Object? arguments) {
    if (arguments is SolveFlowArgs) return arguments;
    return null;
  }

  static SolveResultArgs? _resultArgsFrom(Object? arguments) {
    if (arguments is SolveResultArgs) return arguments;
    return null;
  }

  static Widget _withSubject(
    Object? arguments, {
    required String title,
    required Widget Function(Subject subject) builder,
  }) {
    final Subject? subject = _subjectFrom(arguments);
    if (subject == null) {
      return _RouteArgumentsMissingScreen(
        title: title,
        argumentType: 'Subject',
      );
    }
    return builder(subject);
  }

  static Widget _withSolveArgs(
    Object? arguments, {
    required String title,
    required Widget Function(SolveFlowArgs args) builder,
  }) {
    final SolveFlowArgs? args = _solveArgsFrom(arguments);
    if (args == null) {
      return _RouteArgumentsMissingScreen(
        title: title,
        argumentType: 'SolveFlowArgs',
      );
    }
    return builder(args);
  }

  static Widget _withResultArgs(
    Object? arguments, {
    required String title,
    required Widget Function(SolveResultArgs args) builder,
  }) {
    final SolveResultArgs? args = _resultArgsFrom(arguments);
    if (args == null) {
      return _RouteArgumentsMissingScreen(
        title: title,
        argumentType: 'SolveResultArgs',
      );
    }
    return builder(args);
  }
}

/// Friendly fallback shown when a route is opened without its required data.
class _RouteArgumentsMissingScreen extends StatelessWidget {
  const _RouteArgumentsMissingScreen({
    required this.title,
    required this.argumentType,
  });

  final String title;
  final String argumentType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: AppSpacing.screenInsets,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.info_outline_rounded,
                size: 56,
                color: ChildColors.primaryOrange,
              ),
              const SizedBox(height: AppSpacing.cardSpacing),
              const Text(
                'لا توجد بيانات كافية لعرض هذه الصفحة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ChildColors.textDark,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '($argumentType)',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: ChildColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
