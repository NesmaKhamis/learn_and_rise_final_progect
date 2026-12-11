import 'package:cloud_firestore/cloud_firestore.dart';

class Subject {
  const Subject({
    required this.id,
    required this.title,
    required this.description,
    required this.grade,
    required this.order,
    required this.isActive,
    this.imageUrl,
    this.themeColor,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String grade;
  final int order;
  final bool isActive;
  final String? imageUrl;
  final String? themeColor;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Subject.fromMap(String id, Map<String, dynamic> map) {
    return Subject(
      id: id,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      grade: (map['grade'] as String?) ?? '',
      order: _asInt(map['order']),
      isActive: (map['isActive'] as bool?) ?? true,
      imageUrl: map['imageUrl'] as String?,
      themeColor: map['themeColor'] as String?,
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Subject copyWith({String? grade}) {
    if (grade == null) return this;
    return Subject(
      id: id,
      title: title,
      description: description,
      grade: grade,
      order: order,
      isActive: isActive,
      imageUrl: imageUrl,
      themeColor: themeColor,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'description': description,
      'grade': grade,
      'order': order,
      'isActive': isActive,
      'imageUrl': imageUrl,
      'themeColor': themeColor,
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
