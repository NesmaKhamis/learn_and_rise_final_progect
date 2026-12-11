import 'package:cloud_firestore/cloud_firestore.dart';

class Challenge {
  const Challenge({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.description,
    required this.pointsReward,
    required this.starsReward,
    required this.difficulty,
    required this.isActive,
    this.grade = '',
    this.imageUrl,
    this.durationSeconds,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;

  /// Owning grade id (`grade_1`/`grade_2`/`grade_3`); empty for legacy
  /// documents seeded before per-grade content existed.
  final String grade;
  final String title;
  final String description;
  final int pointsReward;
  final int starsReward;
  final String difficulty;
  final bool isActive;
  final String? imageUrl;
  final int? durationSeconds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Challenge.fromMap(String id, Map<String, dynamic> map) {
    return Challenge(
      id: id,
      subjectId: (map['subjectId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      pointsReward: _asInt(map['pointsReward']),
      starsReward: _asInt(map['starsReward']),
      difficulty: (map['difficulty'] as String?) ?? 'easy',
      isActive: (map['isActive'] as bool?) ?? true,
      grade: (map['grade'] as String?) ?? '',
      imageUrl: map['imageUrl'] as String?,
      durationSeconds: _asNullableInt(map['durationSeconds']),
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'subjectId': subjectId,
      'title': title,
      'description': description,
      'pointsReward': pointsReward,
      'starsReward': starsReward,
      'difficulty': difficulty,
      'isActive': isActive,
      'grade': grade,
      'imageUrl': imageUrl,
      'durationSeconds': durationSeconds,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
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

int? _asNullableInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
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
