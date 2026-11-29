import '../../data/models/solve_activity.dart';
import '../../features/dashboard_screen/dashboard_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String userSelection = '/user-selection';
  static const String studentLogin = '/student-login';
  static const String levelSelection = '/level-selection';
  static const String homeShell = '/home-shell';
  static const String subjectModule = '/subject-module';
  static const String lessons = '/lessons';
  static const String lessonDetail = '/lesson-detail';
  static const String homeworks = '/homeworks';
  static const String solveHomework = '/solve-homework';
  static const String arabicHomework = '/arabic-homework';
  static const String mathHomework = '/math-homework';
  static const String mathHomeworkDetail = '/math-homework-detail';
  static const String mathHomeworkComplete = '/math-homework-complete';
  static const String challenges = '/challenges';
  static const String solveChallenge = '/solve-challenge';
  static const String mathChallenge = '/math-challenge';
  static const String solveQuiz = '/solve-quiz';
  static const String challengeSuccess = '/challenge-success';
  static const String completion = '/completion';
  static const String dashboard = '/dashboard';
  static const String characterSelection = '/character-selection';
  static const String avatarSelection = '/avatarSelection';
  static String solveRouteFor(SolveActivityType type) {
    switch (type) {
      case SolveActivityType.homework:
        return solveHomework;
      case SolveActivityType.challenge:
        return solveChallenge;
      case SolveActivityType.quiz:
        return solveQuiz;
    }
  }
}