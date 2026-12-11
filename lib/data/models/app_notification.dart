import 'package:cloud_firestore/cloud_firestore.dart';

/// A real Firestore `notifications` document sent by a teacher to a student
/// (and therefore to every parent linked to that student).
class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.studentId,
    required this.parentIds,
    required this.studentName,
    required this.grade,
    required this.subject,
    required this.teacherName,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.readBy = const <String>[],
  });

  final String id;
  final String studentId;
  final List<String> parentIds;
  final String studentName;

  /// Bare grade number (`'1'`, `'2'`, `'3'`).
  final String grade;

  /// One of `arabic`, `math`, `science`, `english`.
  final String subject;
  final String teacherName;
  final String title;
  final String message;
  final bool isRead;
  final List<String> readBy;
  final DateTime createdAt;

  bool isReadBy(String parentId) => isRead || readBy.contains(parentId);

  AppNotificationModel copyWith({
    String? id,
    String? studentId,
    List<String>? parentIds,
    String? studentName,
    String? grade,
    String? subject,
    String? teacherName,
    String? title,
    String? message,
    bool? isRead,
    List<String>? readBy,
    DateTime? createdAt,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      parentIds: parentIds ?? this.parentIds,
      studentName: studentName ?? this.studentName,
      grade: grade ?? this.grade,
      subject: subject ?? this.subject,
      teacherName: teacherName ?? this.teacherName,
      title: title ?? this.title,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      readBy: readBy ?? this.readBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AppNotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return AppNotificationModel(
      id: _asString(map['id'] ?? id, fallback: id),
      studentId: _asString(map['studentId'] ?? map['student_id']),
      parentIds: _asStringList(map['parentIds'] ?? map['parent_ids']),
      studentName: _asString(
        map['studentName'] ?? map['student_name'] ?? map['name'],
      ),
      grade: _asString(map['grade']),
      subject: _asString(map['subject'], fallback: 'arabic'),
      teacherName: _asString(
        map['teacherName'] ?? map['teacher_name'] ?? map['teacher'],
        fallback: 'المعلم',
      ),
      title: _asString(map['title'], fallback: 'ملاحظة جديدة'),
      message: _asString(map['message'] ?? map['body']),
      isRead: map['isRead'] as bool? ?? false,
      readBy: _asStringList(map['readBy'] ?? map['read_by']),
      createdAt:
          _asDateTime(map['createdAt'] ?? map['created_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'studentId': studentId,
      'parentIds': parentIds,
      'studentName': studentName,
      'grade': grade,
      'subject': subject,
      'teacherName': teacherName,
      'title': title,
      'message': message,
      'isRead': isRead,
      'readBy': readBy,
      'createdAt': createdAt,
    };
  }
}

String _asString(Object? value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

List<String> _asStringList(Object? value) {
  if (value == null) return const <String>[];
  if (value is Iterable) {
    return value
        .map((dynamic item) => item?.toString().trim() ?? '')
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }
  final String text = value.toString().trim();
  return text.isEmpty ? const <String>[] : <String>[text];
}

DateTime? _asDateTime(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.tryParse(value?.toString() ?? '');
}
