import 'quiz_question.dart';

enum SolveActivityType {
  homework,
  challenge,
  quiz,
}

class SolveActivity {
  const SolveActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.questions,
    required this.pointsReward,
    required this.starsReward,
  });

  final String id;
  final String title;
  final String description;
  final SolveActivityType type;
  final List<QuizQuestion> questions;
  final int pointsReward;
  final int starsReward;
}

class SolveResult {
  const SolveResult({
    required this.activity,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.earnedPoints,
    required this.earnedStars,
  });

  final SolveActivity activity;
  final int correctAnswers;
  final int totalQuestions;
  final int earnedPoints;
  final int earnedStars;

  double get completionRate {
    if (totalQuestions == 0) {
      return 0;
    }
    return correctAnswers / totalQuestions;
  }
}
