import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/grade/student_grade.dart';
import '../curriculum/grade_curriculum.dart';
import '../models/models.dart';
import 'firebase_paths.dart';

/// Seeds the shared subject catalogue, the full per-grade curriculum
/// (`grade_1`/`grade_2`/`grade_3` lessons, homeworks, challenges and
/// questions from [GradeCurriculum]), and the four default teacher
/// accounts into Firestore — so neither curriculum nor `teachers`
/// documents ever have to be created by hand in the Firebase Console.
///
/// `seedIfNeeded` is idempotent: on later launches it only writes the
/// grade curriculum when a sentinel document is missing, and only creates
/// default teachers whose Teacher Code is not already present, so
/// databases seeded before per-grade (or expanded) content existed are
/// upgraded in place.
class FirestoreSeedService {
  FirestoreSeedService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// The auto-seeded default teacher accounts (see
  /// [TeacherModel.defaultSeedTeachers]).
  static List<TeacherModel> get defaultTeachers =>
      TeacherModel.defaultSeedTeachers;

  /// Creates any missing default teachers in `teachers` (matched by
  /// Teacher Code, then document id). Returns how many were created.
  /// Existing/manual accounts are never overwritten.
  Future<int> seedTeachersIfNeeded() async {
    final CollectionReference<Map<String, dynamic>> teachers = _firestore
        .collection(FirebasePaths.teachers);
    final DateTime now = DateTime.now();
    final WriteBatch batch = _firestore.batch();
    int created = 0;

    for (final TeacherModel teacher in defaultTeachers) {
      final QuerySnapshot<Map<String, dynamic>> byCode = await teachers
          .where('teacherCode', isEqualTo: teacher.teacherCode)
          .limit(1)
          .get();
      if (byCode.docs.isNotEmpty) continue;

      final DocumentReference<Map<String, dynamic>> ref = teachers.doc(
        teacher.teacherId,
      );
      final DocumentSnapshot<Map<String, dynamic>> existing = await ref.get();
      if (existing.exists) continue;

      batch.set(ref, <String, dynamic>{
        ...teacher.toMap(),
        // Spec'd school assignment: every default teacher covers all grades.
        'assignedGrades': <int>[1, 2, 3],
        'createdAt': now,
        'updatedAt': now,
      });
      created++;
    }

    if (created > 0) await batch.commit();
    return created;
  }

  Future<void> seedIfNeeded() async {
    // Teacher accounts first (best-effort: a teachers-seeding failure must
    // not block curriculum seeding or app startup; login retries lazily).
    try {
      await seedTeachersIfNeeded();
    } catch (_) {
      // TeacherLoginController re-runs the idempotent seeding on sign-in.
    }
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.subjects)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      final WriteBatch batch = _firestore.batch();
      _writeSubjects(batch);
      _writeGradeCurriculum(batch);
      await batch.commit();
      return;
    }

    // Subjects already exist (possibly from a pre-grade build): make sure
    // the full grade curriculum is present. Sentinels cover the original
    // per-grade seed (Grade 3 lesson 1), the expanded Grade 1 Science /
    // Grade 2 content (sixth Science homework), and the latest Grade 3
    // expansion (eighth Math homework) — writing is idempotent (merge by
    // document id), so re-running only upserts.
    final DocumentSnapshot<Map<String, dynamic>> sentinel = await _firestore
        .collection(FirebasePaths.lessons)
        .doc('math_${StudentGrade.grade3Id}_lesson_1')
        .get();
    final DocumentSnapshot<Map<String, dynamic>> expansionSentinel =
        await _firestore
            .collection(FirebasePaths.homeworks)
            .doc('science_${StudentGrade.grade1Id}_hw6')
            .get();
    final DocumentSnapshot<Map<String, dynamic>> grade3ExpansionSentinel =
        await _firestore
            .collection(FirebasePaths.homeworks)
            .doc('math_${StudentGrade.grade3Id}_hw8')
            .get();
    if (!sentinel.exists ||
        !expansionSentinel.exists ||
        !grade3ExpansionSentinel.exists) {
      final WriteBatch batch = _firestore.batch();
      _writeGradeCurriculum(batch);
      await batch.commit();
    }
  }

  void _writeSubjects(WriteBatch batch) {
    // Subjects are a single shared catalogue keyed by subject id; the
    // grade a student sees is stamped by ContentService at read time.
    for (final Subject subject in GradeCurriculum.subjectsForGrade(
      StudentGrade.grade1Id,
    )) {
      batch.set(
        _firestore.collection(FirebasePaths.subjects).doc(subject.id),
        subject.toMap(),
      );
    }
  }

  void _writeGradeCurriculum(WriteBatch batch) {
    final DateTime now = DateTime.now();

    for (final Lesson lesson in GradeCurriculum.allLessons) {
      batch.set(
        _firestore.collection(FirebasePaths.lessons).doc(lesson.id),
        <String, dynamic>{
          ...lesson.toMap(),
          'createdAt': now,
          'updatedAt': now,
        },
      );
    }

    for (final Homework homework in GradeCurriculum.allHomeworks) {
      batch.set(
        _firestore.collection(FirebasePaths.homeworks).doc(homework.id),
        <String, dynamic>{
          ...homework.toMap(),
          'createdAt': now,
          'updatedAt': now,
        },
      );
    }

    for (final Challenge challenge in GradeCurriculum.allChallenges) {
      batch.set(
        _firestore.collection(FirebasePaths.challenges).doc(challenge.id),
        <String, dynamic>{
          ...challenge.toMap(),
          'createdAt': now,
          'updatedAt': now,
        },
      );
    }

    for (final QuizQuestion question in GradeCurriculum.allQuestions) {
      batch.set(
        _firestore.collection(FirebasePaths.quizQuestions).doc(question.id),
        <String, dynamic>{...question.toMap(), 'createdAt': now},
      );
    }
  }
}
