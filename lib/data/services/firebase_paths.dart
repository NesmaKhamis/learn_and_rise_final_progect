class FirebasePaths {
  static const String users = 'users';
  static const String subjects = 'subjects';
  static const String lessons = 'lessons';
  static const String challenges = 'challenges';
  static const String homeworks = 'homeworks';
  static const String quizQuestions = 'quiz_questions';
  static const String progress = 'progress';

  static String userDocument(String userId) => '$users/$userId';

  static String userProgressCollection(String userId) =>
      '${userDocument(userId)}/$progress';
}
