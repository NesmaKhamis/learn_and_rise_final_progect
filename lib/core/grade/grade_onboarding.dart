import '../../routes/app_routes.dart';

/// Routing rules for the login-first, one-time grade selection flow.
///
/// Centralised here (pure functions, no widget/Firebase dependencies) so the
/// splash screen, student login, avatar selection and grade selection all
/// make the identical decision — and the rules are unit-testable:
///
///  * no student session          -> Welcome
///  * session, grade not chosen   -> Level Selection (shown once)
///  * session, grade saved        -> Student Home (`HomeShell`) directly
class GradeOnboarding {
  GradeOnboarding._();

  /// Route after a successful student sign-in.
  ///
  /// A student who already saved a grade goes straight to Student Home;
  /// a first-time student is sent to avatar selection, which then continues
  /// to the (one-time) grade selection screen when no grade is saved.
  static String routeAfterLogin({required bool hasSavedGrade}) {
    return hasSavedGrade ? AppRoutes.homeShell : AppRoutes.avatarSelection;
  }

  /// Route after the avatar step of first-time onboarding: straight to
  /// Student Home when a grade is already saved, otherwise on to the
  /// one-time grade selection screen.
  static String routeAfterAvatar({required bool hasSavedGrade}) {
    return hasSavedGrade ? AppRoutes.homeShell : AppRoutes.levelSelection;
  }

  /// Route when the app is (re)launched.
  static String routeOnLaunch({
    required bool hasRealStudent,
    required bool hasSavedGrade,
  }) {
    if (!hasRealStudent) return AppRoutes.welcome;
    return hasSavedGrade ? AppRoutes.homeShell : AppRoutes.levelSelection;
  }

  /// Route after the student picks (or manually switches) a grade.
  static String routeAfterGradeSelection() => AppRoutes.homeShell;
}
