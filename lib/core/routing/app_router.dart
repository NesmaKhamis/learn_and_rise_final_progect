import 'package:flutter/material.dart';

// 🛠️ تأكدي من عمل استيراد للشاشة الجديدة تبعت الأفاتار اللي عدلناها سوا
import '../../features/avatar_selection_screen/avatar_selection_screen.dart';

import '../../features/character_selection/character_selection_screen.dart';
import '../../features/math_homework/view/math_homework.dart';
import '../../features/math_homework/view/math_homework_detail_screen.dart';
import '../../features/math_homework/view/math_homework_complete_screen.dart';
import '../../features/challenge_success/view/challenge_success_screen.dart';
import '../../features/challenges/view/challenges_screen.dart';
import '../../features/completion/view/completion_screen.dart';
import '../../features/lessons_list/view/lessons_list_screen.dart';
import '../../features/level_selection/view/level_selection_screen.dart';
import '../../features/arabic_home_work/view/arabic_home_work_screen.dart';
import '../../features/list_of_homeworks/view/list_of_homeworks_screen.dart';
import '../../features/math_module/view/math_module_screen.dart';
import '../../features/math_challenges/view/math_challenges_screen.dart';
import '../../features/math_quiz/view/math_quiz_secreen.dart';
import '../../features/splash/view/splsh_screen.dart';
import '../../features/student_login/view/student_login_screen.dart';
import '../../features/user_selection/view/user_selection_screen.dart';
import '../widgets/bottom_navigation_bar.dart';
import 'app_routes.dart';
import 'route_arguments.dart';
import '../../features/dashboard_screen/dashboard_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _material(const SplashScreen(), settings);
      case AppRoutes.userSelection:
        return _material(const UserSelectionScreen(), settings);
      case AppRoutes.studentLogin:
        return _material(const StudentLoginScreen(), settings);

    // 🛠️ الـ Case السحرية اللي كانت ناقصة ومخربة الدنيا كلها:
      case AppRoutes.avatarSelection:
        return _material(const AvatarSelectionScreen(), settings);

      case AppRoutes.levelSelection:
        return _material(const LevelSelectionScreen(), settings);
      case AppRoutes.homeShell:
        return _material(const BottomNavigationBarScreen(), settings);
      case AppRoutes.subjectModule:
        final SubjectRouteArgs args = settings.arguments as SubjectRouteArgs;
        return _material(MathModuleScreen(subject: args.subject), settings);
      case AppRoutes.lessons:
        final SubjectRouteArgs args = settings.arguments as SubjectRouteArgs;
        return _material(LessonsListScreen(subject: args.subject), settings);

      case AppRoutes.homeworks:
        final SubjectRouteArgs args = settings.arguments as SubjectRouteArgs;
        return _material(ListOfHomeworksScreen(subject: args.subject), settings);

      case AppRoutes.mathHomework:
        final mathArgs = settings.arguments as SolveFlowArgs;
        return _material(MathHomeworkScreen(args: mathArgs), settings);

      case AppRoutes.arabicHomework:
        final arabicArgs = settings.arguments as SolveFlowArgs;
        return _material(ArabicHomeWorkScreen(args: arabicArgs), settings);

      case AppRoutes.mathHomeworkDetail:
        final detailArgs = settings.arguments is SolveFlowArgs
            ? settings.arguments as SolveFlowArgs
            : null;
        return _material(MathHomeworkScreen(args: detailArgs!), settings);

      case AppRoutes.mathHomeworkComplete:
        final completeArgs = settings.arguments is SolveFlowArgs
            ? settings.arguments as SolveFlowArgs
            : null;
        return _material(MathHomeworkCompleteScreen(args: completeArgs), settings);

      case AppRoutes.characterSelection:
        return _material(const CharacterSelectionScreen(), settings);

      case AppRoutes.solveHomework:
      case AppRoutes.solveChallenge:
      case AppRoutes.solveQuiz:
        final args = settings.arguments as SolveFlowArgs;
        return _material(MathQuizApp(args: args), settings);

      case AppRoutes.mathChallenge:
        final args = settings.arguments as SolveFlowArgs;
        return _material(MathChallengesScreen(args: args), settings);

      case AppRoutes.challenges:
        if (settings.arguments is SubjectRouteArgs) {
          final args = settings.arguments as SubjectRouteArgs;
          return _material(ChallengesScreen(subject: args.subject), settings);
        }
        return _material(const ChallengesScreen(), settings);

      case AppRoutes.challengeSuccess:
        final args = settings.arguments as SolveResultArgs;
        return _material(ChallengeSuccessScreen(args: args), settings);

      case AppRoutes.dashboard:
        return _material(const DashboardScreen(), settings);

      case AppRoutes.completion:
        final args = settings.arguments as SolveResultArgs;
        return _material(CompletionScreen(args: args), settings);

      default:
      // للامان: لو الراوت تاه، خليه يروح لاختيار اليوزر بدل ما يعلق في حلقة السبلاش
        return _material(const UserSelectionScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _material(Widget child, RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}