class FirebasePaths {
  static const String users = 'users';
  static const String subjects = 'subjects';
  static const String lessons = 'lessons';
  static const String challenges = 'challenges';
  static const String homeworks = 'homeworks';
  static const String quizQuestions = 'quiz_questions';
  static const String progress = 'progress';

  /// Unified student profiles linked to one or more parents.
  static const String students = 'students';

  /// Teacher profiles (name + subject + assigned grades).
  static const String teachers = 'teachers';

  /// Real teacher notes delivered to students and their linked parents.
  static const String notifications = 'notifications';

  static String userDocument(String userId) => '$users/$userId';

  static String userProgressCollection(String userId) =>
      '${userDocument(userId)}/$progress';

  static String studentDocument(String studentId) => '$students/$studentId';

  static String teacherDocument(String teacherId) => '$teachers/$teacherId';

  static String notificationDocument(String notificationId) =>
      '$notifications/$notificationId';
}
