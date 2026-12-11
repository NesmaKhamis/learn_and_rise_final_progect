import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/grade/student_grade.dart';
import '../curriculum/grade_curriculum.dart';
import '../models/models.dart';
import 'app_progress_service.dart';
import 'firebase_paths.dart';

/// Firestore content access with an offline-first local cache.
///
/// Every list query tries Firestore first (with a short timeout so screens
/// never stall on a bad connection); on success the result is cached in
/// SharedPreferences as JSON, and on any failure the cached copy is
/// returned instead of throwing.
///
/// Content is grade-scoped: callers pass the student's grade (or it is
/// resolved from the active `AppProgressService` session) and only items
/// belonging to that grade are returned. Legacy documents/cache entries
/// without a `grade` field are treated as Grade 1 content (they were seeded
/// for Grade 1). When neither Firestore nor the cache has content for the
/// requested grade, the bundled [GradeCurriculum] catalog for that grade is
/// returned so every grade always shows its own distinct lessons/homeworks.
/// With no grade context at all the historical behaviour is preserved
/// (unfiltered query, then the legacy cache, then an empty list).
class ContentService {
  ContentService({FirebaseFirestore? firestore})
    : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;

  /// Resolved lazily so constructing the service never touches Firebase
  /// before [Firebase.initializeApp] has run (e.g. in widget tests).
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  static const Duration _networkTimeout = Duration(seconds: 6);

  /// Resolves the grade to serve: explicit argument first, then the active
  /// student session's saved grade. Empty string means "no grade context".
  static String resolveGrade([String? grade]) {
    final String? explicit = grade == null || grade.isEmpty
        ? null
        : StudentGrade.normalizeGradeId(grade);
    if (explicit != null) return explicit;
    if (grade != null && grade.isNotEmpty) return grade;
    try {
      return AppProgressService.instance.savedGradeId ?? '';
    } catch (_) {
      return '';
    }
  }

  /// True when an item stored with [itemGrade] belongs to [requestedGrade].
  /// Legacy (ungraded) items count as Grade 1 content.
  static bool matchesGrade(String itemGrade, String requestedGrade) {
    if (requestedGrade.isEmpty) return true;
    final String? item = StudentGrade.normalizeGradeId(itemGrade);
    if (item == null) return requestedGrade == StudentGrade.grade1Id;
    return item == requestedGrade;
  }

  Future<List<Subject>> getSubjects({String? grade}) async {
    final String resolved = resolveGrade(grade);
    final List<Subject> subjects = await _resolveList<Subject>(
      scopedKey: 'cache_subjects_${resolved.isEmpty ? 'all' : resolved}',
      legacyKey: 'cache_subjects_all',
      fetch: () async {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
            .collection(FirebasePaths.subjects)
            .where('isActive', isEqualTo: true)
            .get();
        final List<Subject> subjects = snapshot.docs
            .map((doc) => Subject.fromMap(doc.id, doc.data()))
            .toList();
        // Subjects are a shared catalogue; the grade is the student's
        // context, so stamp the requested grade onto every subject.
        return resolved.isEmpty
            ? subjects
            : subjects.map((Subject s) => s.copyWith(grade: resolved)).toList();
      },
      filter: (Subject subject) => true,
      idOf: (Subject subject) => subject.id,
      toMap: (Subject subject) => subject.toMap(),
      fromMap: Subject.fromMap,
      compare: (Subject a, Subject b) => a.order.compareTo(b.order),
      fallback: () => resolved.isEmpty
          ? const <Subject>[]
          : GradeCurriculum.subjectsForGrade(resolved),
    );
    if (resolved.isEmpty) return subjects;
    return subjects.map((Subject s) => s.copyWith(grade: resolved)).toList();
  }

  Future<List<Lesson>> getLessons(String subjectId, {String? grade}) {
    final String resolved = resolveGrade(grade);
    return _resolveList<Lesson>(
      scopedKey: resolved.isEmpty
          ? 'cache_lessons_$subjectId'
          : 'cache_lessons_${subjectId}_$resolved',
      legacyKey: 'cache_lessons_$subjectId',
      fetch: () async {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
            .collection(FirebasePaths.lessons)
            .where('subjectId', isEqualTo: subjectId)
            .get();
        return snapshot.docs
            .map((doc) => Lesson.fromMap(doc.id, doc.data()))
            .toList();
      },
      filter: (Lesson lesson) => matchesGrade(lesson.grade, resolved),
      idOf: (Lesson lesson) => lesson.id,
      toMap: (Lesson lesson) => lesson.toMap(),
      fromMap: Lesson.fromMap,
      compare: (Lesson a, Lesson b) => a.order.compareTo(b.order),
      fallback: () => resolved.isEmpty
          ? const <Lesson>[]
          : GradeCurriculum.lessonsForGrade(subjectId, resolved),
    );
  }

  Future<List<Challenge>> getChallenges(String subjectId, {String? grade}) {
    final String resolved = resolveGrade(grade);
    return _resolveList<Challenge>(
      scopedKey: resolved.isEmpty
          ? 'cache_challenges_$subjectId'
          : 'cache_challenges_${subjectId}_$resolved',
      legacyKey: 'cache_challenges_$subjectId',
      fetch: () async {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
            .collection(FirebasePaths.challenges)
            .where('subjectId', isEqualTo: subjectId)
            .where('isActive', isEqualTo: true)
            .get();
        return snapshot.docs
            .map((doc) => Challenge.fromMap(doc.id, doc.data()))
            .toList();
      },
      filter: (Challenge challenge) => matchesGrade(challenge.grade, resolved),
      idOf: (Challenge challenge) => challenge.id,
      toMap: (Challenge challenge) => challenge.toMap(),
      fromMap: Challenge.fromMap,
      compare: (Challenge a, Challenge b) => a.title.compareTo(b.title),
      fallback: () => resolved.isEmpty
          ? const <Challenge>[]
          : GradeCurriculum.challengesForGrade(subjectId, resolved),
    );
  }

  Future<List<Homework>> getHomeworks(String subjectId, {String? grade}) {
    final String resolved = resolveGrade(grade);
    return _resolveList<Homework>(
      scopedKey: resolved.isEmpty
          ? 'cache_homeworks_$subjectId'
          : 'cache_homeworks_${subjectId}_$resolved',
      legacyKey: 'cache_homeworks_$subjectId',
      fetch: () async {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
            .collection(FirebasePaths.homeworks)
            .where('subjectId', isEqualTo: subjectId)
            .get();
        return snapshot.docs
            .map((doc) => Homework.fromMap(doc.id, doc.data()))
            .toList();
      },
      filter: (Homework homework) => matchesGrade(homework.grade, resolved),
      idOf: (Homework homework) => homework.id,
      toMap: (Homework homework) => homework.toMap(),
      fromMap: Homework.fromMap,
      compare: _compareHomeworks,
      fallback: () => resolved.isEmpty
          ? const <Homework>[]
          : GradeCurriculum.homeworksForGrade(subjectId, resolved),
    );
  }

  /// Stage order first (sequential unlocking), then title for legacy items
  /// that carry no explicit order.
  static int _compareHomeworks(Homework a, Homework b) {
    final int byOrder = a.order.compareTo(b.order);
    if (byOrder != 0) return byOrder;
    return a.title.compareTo(b.title);
  }

  Future<List<QuizQuestion>> getQuizQuestions(
    String subjectId, {
    String? grade,
  }) async {
    final String resolved = resolveGrade(grade);
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection(FirebasePaths.quizQuestions)
          .where('subjectId', isEqualTo: subjectId)
          .where('parentType', isEqualTo: 'quiz')
          .get()
          .timeout(_networkTimeout);
      final List<QuizQuestion> questions = snapshot.docs
          .map((doc) => QuizQuestion.fromMap(doc.id, doc.data()))
          .where((QuizQuestion q) => matchesGrade(q.grade, resolved))
          .toList();
      questions.sort((a, b) => a.order.compareTo(b.order));
      if (questions.isNotEmpty || resolved.isEmpty) return questions;
    } catch (_) {
      if (resolved.isEmpty) return const <QuizQuestion>[];
    }
    return GradeCurriculum.quizQuestionsFor(subjectId, resolved);
  }

  Future<List<QuizQuestion>> getQuestionsForActivity({
    required String parentId,
    required String parentType,
    String? grade,
  }) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection(FirebasePaths.quizQuestions)
          .where('parentId', isEqualTo: parentId)
          .where('parentType', isEqualTo: parentType)
          .get()
          .timeout(_networkTimeout);
      final String resolved = resolveGrade(grade);
      final List<QuizQuestion> questions = snapshot.docs
          .map((doc) => QuizQuestion.fromMap(doc.id, doc.data()))
          .where((QuizQuestion q) => matchesGrade(q.grade, resolved))
          .toList();
      questions.sort((a, b) => a.order.compareTo(b.order));
      if (questions.isNotEmpty) return questions;
    } catch (_) {
      // Offline / no Firestore: fall through to the grade catalog below.
    }
    return GradeCurriculum.questionsForActivity(
      parentId,
      parentType,
      gradeId: grade,
    );
  }

  Future<SolveActivity> getHomeworkActivity(Homework homework) async {
    final List<QuizQuestion> questions = await getQuestionsForActivity(
      parentId: homework.id,
      parentType: 'homework',
      grade: homework.grade,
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
      grade: challenge.grade,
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
    final String resolved = resolveGrade(subject.grade);
    final List<QuizQuestion> questions = await getQuestionsForActivity(
      parentId: subject.id,
      parentType: 'quiz',
      grade: resolved,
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

  // ---------------------------------------------------------------------------
  // Offline cache helpers
  // ---------------------------------------------------------------------------

  /// Firestore -> grade-scoped cache -> legacy cache -> bundled fallback.
  /// A successful-but-empty (after grade filtering) Firestore result is
  /// treated as a miss so unseeded grades still render their own content.
  Future<List<T>> _resolveList<T>({
    required String scopedKey,
    required String? legacyKey,
    required Future<List<T>> Function() fetch,
    required bool Function(T item) filter,
    required String Function(T item) idOf,
    required Map<String, dynamic> Function(T item) toMap,
    required T Function(String id, Map<String, dynamic> map) fromMap,
    required int Function(T a, T b) compare,
    required List<T> Function() fallback,
  }) async {
    try {
      final List<T> result = (await fetch().timeout(
        _networkTimeout,
      )).where(filter).toList();
      if (result.isNotEmpty) {
        result.sort(compare);
        await _writeCache(
          scopedKey,
          result
              .map(
                (T item) => <String, dynamic>{
                  'id': idOf(item),
                  ..._jsonSafeMap(toMap(item)),
                },
              )
              .toList(),
        );
        return result;
      }
    } catch (_) {
      // Offline / Firestore unavailable: try the caches next.
    }

    final List<String> keys = <String>[
      scopedKey,
      if (legacyKey != null && legacyKey != scopedKey) legacyKey,
    ];
    for (final String key in keys) {
      final List<T>? cached = await _readCache<T>(key, fromMap, compare);
      if (cached != null) {
        final List<T> filtered = cached.where(filter).toList();
        if (filtered.isNotEmpty) return filtered;
      }
    }
    return fallback();
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(
    String cacheKey,
    List<Map<String, dynamic>> items,
  ) async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    try {
      await prefs.setString(cacheKey, jsonEncode(items));
    } catch (_) {
      // Cache write failures must never break content loading.
    }
  }

  Future<List<T>?> _readCache<T>(
    String cacheKey,
    T Function(String id, Map<String, dynamic> map) fromMap,
    int Function(T a, T b) compare,
  ) async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return null;
    try {
      final String? raw = prefs.getString(cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final List<T> items = <T>[];
      for (final Object? entry in decoded) {
        if (entry is! Map) continue;
        final Map<String, dynamic> map = Map<String, dynamic>.from(
          entry.cast<dynamic, dynamic>().map(
            (Object? key, Object? value) =>
                MapEntry<String, dynamic>('$key', _restoreDates('$key', value)),
          ),
        );
        final String id = map.remove('id')?.toString() ?? '';
        items.add(fromMap(id, map));
      }
      items.sort(compare);
      return items;
    } catch (_) {
      return null;
    }
  }

  /// Converts DateTime/Timestamp values so the map survives [jsonEncode].
  Map<String, dynamic> _jsonSafeMap(Map<String, dynamic> map) {
    return map.map((String key, dynamic value) {
      if (value is DateTime) {
        return MapEntry<String, dynamic>(key, value.toIso8601String());
      }
      if (value is Timestamp) {
        return MapEntry<String, dynamic>(key, value.toDate().toIso8601String());
      }
      return MapEntry<String, dynamic>(key, value);
    });
  }

  dynamic _restoreDates(String key, dynamic value) {
    if (value is String && key.toLowerCase().contains('date')) {
      return DateTime.tryParse(value) ?? value;
    }
    return value;
  }
}
