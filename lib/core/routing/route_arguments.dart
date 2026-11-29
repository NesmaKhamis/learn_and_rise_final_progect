import '../../data/models/models.dart';

class SubjectRouteArgs {
  const SubjectRouteArgs({required this.subject});

  final Subject subject;
}

class LessonRouteArgs {
  const LessonRouteArgs({
    required this.subject,
    required this.lesson,
  });

  final Subject subject;
  final Lesson lesson;
}

class SolveFlowArgs {
  const SolveFlowArgs({
    required this.subject,
    required this.activity,
  });

  final Subject subject;
  final SolveActivity activity;
}

class SolveResultArgs {
  const SolveResultArgs({
    required this.subject,
    required this.result,
  });

  final Subject subject;
  final SolveResult result;
}
