import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.completedLessons,
    required this.completedChallenges,
    required this.completedHomeworks,
    required this.totalPoints,
    required this.totalStars,
    this.completedLessonIds = const <String>[],
    this.completedHomeworkIds = const <String>[],
    this.completedChallengeIds = const <String>[],
    this.earnedPointsByActivity = const <String, int>{},
    this.earnedStarsByActivity = const <String, int>{},
    this.lastLessonId,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String subjectId;
  final int completedLessons;
  final int completedChallenges;
  final int completedHomeworks;
  final int totalPoints;
  final int totalStars;
  final List<String> completedLessonIds;
  final List<String> completedHomeworkIds;
  final List<String> completedChallengeIds;
  final Map<String, int> earnedPointsByActivity;
  final Map<String, int> earnedStarsByActivity;
  final String? lastLessonId;
  final DateTime? updatedAt;

  factory ProgressSnapshot.fromMap(String id, Map<String, dynamic> map) {
    return ProgressSnapshot(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      subjectId: (map['subjectId'] as String?) ?? '',
      completedLessons: _asInt(map['completedLessons']),
      completedChallenges: _asInt(map['completedChallenges']),
      completedHomeworks: _asInt(map['completedHomeworks']),
      totalPoints: _asInt(map['totalPoints']),
      totalStars: _asInt(map['totalStars']),
      completedLessonIds: _asStringList(map['completedLessonIds']),
      completedHomeworkIds: _asStringList(map['completedHomeworkIds']),
      completedChallengeIds: _asStringList(map['completedChallengeIds']),
      earnedPointsByActivity: _asIntMap(map['earnedPointsByActivity']),
      earnedStarsByActivity: _asIntMap(map['earnedStarsByActivity']),
      lastLessonId: map['lastLessonId'] as String?,
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'subjectId': subjectId,
      'completedLessons': completedLessons,
      'completedChallenges': completedChallenges,
      'completedHomeworks': completedHomeworks,
      'totalPoints': totalPoints,
      'totalStars': totalStars,
      'completedLessonIds': completedLessonIds,
      'completedHomeworkIds': completedHomeworkIds,
      'completedChallengeIds': completedChallengeIds,
      'earnedPointsByActivity': earnedPointsByActivity,
      'earnedStarsByActivity': earnedStarsByActivity,
      'lastLessonId': lastLessonId,
      'updatedAt': updatedAt,
    };
  }

  ProgressSnapshot copyWith({
    String? id,
    String? userId,
    String? subjectId,
    int? completedLessons,
    int? completedChallenges,
    int? completedHomeworks,
    int? totalPoints,
    int? totalStars,
    List<String>? completedLessonIds,
    List<String>? completedHomeworkIds,
    List<String>? completedChallengeIds,
    Map<String, int>? earnedPointsByActivity,
    Map<String, int>? earnedStarsByActivity,
    String? lastLessonId,
    DateTime? updatedAt,
  }) {
    return ProgressSnapshot(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      subjectId: subjectId ?? this.subjectId,
      completedLessons: completedLessons ?? this.completedLessons,
      completedChallenges: completedChallenges ?? this.completedChallenges,
      completedHomeworks: completedHomeworks ?? this.completedHomeworks,
      totalPoints: totalPoints ?? this.totalPoints,
      totalStars: totalStars ?? this.totalStars,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      completedHomeworkIds: completedHomeworkIds ?? this.completedHomeworkIds,
      completedChallengeIds:
          completedChallengeIds ?? this.completedChallengeIds,
      earnedPointsByActivity:
          earnedPointsByActivity ?? this.earnedPointsByActivity,
      earnedStarsByActivity:
          earnedStarsByActivity ?? this.earnedStarsByActivity,
      lastLessonId: lastLessonId ?? this.lastLessonId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return 0;
}

DateTime? _asDateTime(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}

List<String> _asStringList(dynamic value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList();
  }
  return const <String>[];
}

Map<String, int> _asIntMap(dynamic value) {
  if (value is Map) {
    return value.map(
      (key, dynamic mapValue) => MapEntry(key.toString(), _asInt(mapValue)),
    );
  }
  return const <String, int>{};
}
