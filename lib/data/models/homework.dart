import 'package:cloud_firestore/cloud_firestore.dart';

class Homework {
  const Homework({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.description,
    required this.type,
    required this.questionsCount,
    required this.pointsReward,
    required this.isLocked,
    this.grade = '',
    this.order = 0,
    this.dueAt,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;

  /// Owning grade id (`grade_1`/`grade_2`/`grade_3`); empty for legacy
  /// documents seeded before per-grade content existed.
  final String grade;

  /// Stage position inside the subject path (drives sequential unlocking
  /// order); 0 for legacy documents without an explicit order.
  final int order;
  final String title;
  final String description;
  final String type;
  final int questionsCount;
  final int pointsReward;
  final bool isLocked;
  final DateTime? dueAt;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Homework.fromMap(String id, Map<String, dynamic> map) {
    return Homework(
      id: id,
      subjectId: (map['subjectId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'exercise',
      questionsCount: _asInt(map['questionsCount']),
      pointsReward: _asInt(map['pointsReward']),
      isLocked: (map['isLocked'] as bool?) ?? false,
      grade: (map['grade'] as String?) ?? '',
      order: _asInt(map['order']),
      dueAt: _asDateTime(map['dueAt']),
      imageUrl: map['imageUrl'] as String?,
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'subjectId': subjectId,
      'title': title,
      'description': description,
      'type': type,
      'questionsCount': questionsCount,
      'pointsReward': pointsReward,
      'isLocked': isLocked,
      'grade': grade,
      'order': order,
      'dueAt': dueAt,
      'imageUrl': imageUrl,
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

DateTime? _asDateTime(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}
