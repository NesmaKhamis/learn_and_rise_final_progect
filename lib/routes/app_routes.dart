import 'package:learn_and_rise_final_progect/data/models/solve_activity.dart';

/// Central registry of every named route in the app.
///
/// The child routes keep their historical names (for example `homeShell`,
/// `subjectModule`, ...) so existing `Navigator.pushNamed` calls continue to
/// work while the app migrates to GetX navigation.
class AppRoutes {
  AppRoutes._();

  // ---------------------------------------------------------------------------
  // Onboarding / auth
  // ---------------------------------------------------------------------------
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String userSelection = '/user-selection';
  static const String studentLogin = '/student-login';
  static const String avatarSelection = '/avatar-selection';
  static const String characterSelection = '/character-selection';
  static const String levelSelection = '/level-selection';

  // ---------------------------------------------------------------------------
  // Child shell / main tabs
  // ---------------------------------------------------------------------------
  static const String homeShell = '/home-shell';
  static const String dashboard = '/dashboard';
  static const String home = '/home';
  static const String challenges = '/challenges';
  static const String myDrawings = '/my-drawings';

  /// Badges & level screen behind the «إنجازاتي» bottom-nav tab.
  static const String achievements = '/achievements';
  static const String profile = '/profile';
  static const String myProfile = '/my-profile';

  // ---------------------------------------------------------------------------
  // Subject modules
  // ---------------------------------------------------------------------------
  static const String subjectModule = '/subject-module';
  static const String mathModule = '/math-module';
  static const String lessons = '/lessons';
  static const String lessonsList = lessons;
  static const String lessonDetail = '/lesson-detail';
  static const String lessonVideo = '/lesson-video';
  static const String homeworks = '/homeworks';
  static const String listOfHomeworks = homeworks;

  // ---------------------------------------------------------------------------
  // Activities / solving flows
  // ---------------------------------------------------------------------------
  static const String solveHomework = '/solve-homework';
  static const String arabicHomework = '/arabic-homework';
  static const String mathHomework = '/math-homework';
  static const String mathHomeworkDetail = '/math-homework-detail';
  static const String mathHomeworkComplete = '/math-homework-complete';
  static const String solveChallenge = '/solve-challenge';
  static const String mathChallenge = '/math-challenge';
  static const String solveQuiz = '/solve-quiz';
  static const String mathQuiz = '/math-quiz';
  static const String wordChallenge = '/word-challenge';
  static const String challengeSuccess = '/challenge-success';
  static const String completion = '/completion';

  // ---------------------------------------------------------------------------
  // Drawing
  // ---------------------------------------------------------------------------
  static const String drawingHub = '/drawing-hub';
  static const String drawing = '/drawing';

  // ---------------------------------------------------------------------------
  // Teacher experience
  // ---------------------------------------------------------------------------
  static const String teacherLogin = '/teacher-login';
  static const String teacherPortal = '/teacher-portal';

  // Parent experience
  // ---------------------------------------------------------------------------
  static const String parentGate = '/parent-gate';
  static const String parentDashboard = '/parent-dashboard';
  static const String parentChildProgress = '/parent-child-progress';
  static const String parentReports = '/parent-reports';
  static const String parentNotifications = '/parent-notifications';
  static const String parentSchedules = '/parent-schedules';
  static const String parentControls = '/parent-controls';

  // Legacy aliases kept so older `pushNamed` calls keep working. They point
  // at the closest real parent screen in `AppPages`.
  static const String parentLogin = '/parent-login';
  static const String parentShell = '/parent-shell';
  static const String parentHome = '/parent-home';
  static const String parentMessages = '/parent-messages';
  static const String parentProfile = '/parent-profile';
  static const String parentSettings = '/parent-settings';
  static const String parentAddChild = '/parent-add-child';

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
