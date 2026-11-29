import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_paths.dart';

class ContentService {
  ContentService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Subject>> getSubjects({String? grade}) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection(FirebasePaths.subjects)
        .where('isActive', isEqualTo: true);

    if (grade != null && grade.isNotEmpty) {
      query = query.where('grade', isEqualTo: grade);
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
    final List<Subject> subjects = snapshot.docs
        .map((doc) => Subject.fromMap(doc.id, doc.data()))
        .toList();
    subjects.sort((a, b) => a.order.compareTo(b.order));
    return subjects;
  }

  Future<List<Lesson>> getLessons(String subjectId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.lessons)
        .where('subjectId', isEqualTo: subjectId)
        .get();

    final List<Lesson> lessons = snapshot.docs
        .map((doc) => Lesson.fromMap(doc.id, doc.data()))
        .toList();
    lessons.sort((a, b) => a.order.compareTo(b.order));
    return lessons;
  }

  Future<List<Challenge>> getChallenges(String subjectId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.challenges)
        .where('subjectId', isEqualTo: subjectId)
        .where('isActive', isEqualTo: true)
        .get();

    final List<Challenge> challenges = snapshot.docs
        .map((doc) => Challenge.fromMap(doc.id, doc.data()))
        .toList();
    challenges.sort((a, b) => a.title.compareTo(b.title));
    return challenges;
  }

  Future<List<Homework>> getHomeworks(String subjectId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.homeworks)
        .where('subjectId', isEqualTo: subjectId)
        .get();

    final List<Homework> homeworks = snapshot.docs
        .map((doc) => Homework.fromMap(doc.id, doc.data()))
        .toList();
    homeworks.sort((a, b) => a.title.compareTo(b.title));
    return homeworks;
  }

  Future<List<QuizQuestion>> getQuizQuestions(String subjectId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.quizQuestions)
        .where('subjectId', isEqualTo: subjectId)
        .where('parentType', isEqualTo: 'quiz')
        .get();

    final List<QuizQuestion> questions = snapshot.docs
        .map((doc) => QuizQuestion.fromMap(doc.id, doc.data()))
        .toList();
    questions.sort((a, b) => a.order.compareTo(b.order));
    return questions;
  }

  Future<List<QuizQuestion>> getQuestionsForActivity({
    required String parentId,
    required String parentType,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.quizQuestions)
        .where('parentId', isEqualTo: parentId)
        .where('parentType', isEqualTo: parentType)
        .get();

    final List<QuizQuestion> questions = snapshot.docs
        .map((doc) => QuizQuestion.fromMap(doc.id, doc.data()))
        .toList();
    questions.sort((a, b) => a.order.compareTo(b.order));
    return questions;
  }

  Future<SolveActivity> getHomeworkActivity(Homework homework) async {
    final List<QuizQuestion> questions = await getQuestionsForActivity(
      parentId: homework.id,
      parentType: 'homework',
    );

    return SolveActivity(
      id: homework.id,
      title: homework.title,
      description: homework.description,
      type: SolveActivityType.homework,
      questions: questions,
      pointsReward: homework.pointsReward,
      starsReward: 3,
    );
  }

  Future<SolveActivity> getChallengeActivity(Challenge challenge) async {
    final List<QuizQuestion> questions = await getQuestionsForActivity(
      parentId: challenge.id,
      parentType: 'challenge',
    );

    return SolveActivity(
      id: challenge.id,
      title: challenge.title,
      description: challenge.description,
      type: SolveActivityType.challenge,
      questions: questions,
      pointsReward: challenge.pointsReward,
      starsReward: challenge.starsReward,
    );
  }

  Future<SolveActivity> getQuizActivity(Subject subject) async {
    final List<QuizQuestion> questions = await getQuestionsForActivity(
      parentId: subject.id,
      parentType: 'quiz',
    );

    return SolveActivity(
      id: '${subject.id}_quiz',
      title: 'أسئلة عامة',
      description: 'اختبر معلوماتك في ${subject.title}.',
      type: SolveActivityType.quiz,
      questions: questions,
      pointsReward: 80,
      starsReward: 4,
    );
  }
}
