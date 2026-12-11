import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  const Lesson({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.description,
    required this.order,
    required this.durationMinutes,
    required this.isLocked,
    this.grade = '',
    this.imageUrl,
    this.videoUrl,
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
  final int order;
  final int durationMinutes;
  final bool isLocked;
  final String? imageUrl;
  final String? videoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Lesson.fromMap(String id, Map<String, dynamic> map) {
    return Lesson(
      id: id,
      subjectId: (map['subjectId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      order: _asInt(map['order']),
      durationMinutes: _asInt(map['durationMinutes']),
      isLocked: (map['isLocked'] as bool?) ?? false,
      grade: (map['grade'] as String?) ?? '',
      imageUrl: map['imageUrl'] as String?,
      videoUrl: map['videoUrl'] as String?,
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'subjectId': subjectId,
      'title': title,
      'description': description,
      'order': order,
      'durationMinutes': durationMinutes,
      'isLocked': isLocked,
      'grade': grade,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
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
