import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/grade/student_grade.dart';

/// Unified Firestore `students` profile shared by the student, parent and
/// teacher experiences.
///
/// A student document stores both its human identity (`fullName`, `username`,
/// `loginCode`) and its family links (`parentLinkCode`, `parentIds`). The
/// parent experience attaches the signed-in parent's id to [parentIds]; the
/// teacher portal reads the linked parent name(s) for search.
class StudentModel {
  const StudentModel({
    required this.studentId,
    required this.fullName,
    this.username = '',
    this.loginCode = '',
    this.grade = '',
    this.parentLinkCode = '',
    this.parentIds = const <String>[],
    this.parentNames = const <String>[],
    this.avatarPath,
    this.companionPath,
    this.points = 0,
    this.stars = 0,
    this.dailyMinutes = 0,
    this.overallCompletion = 0,
    this.streakDays = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Document id in the `students` collection.
  final String studentId;
  final String fullName;
  final String username;
  final String loginCode;

  /// Bare grade number (`'1'`, `'2'` or `'3'`); empty when not chosen yet.
  final String grade;

  /// Short family code a parent can use to link this child (`LR-1234`).
  final String parentLinkCode;

  /// Every parent account attached to this student (supports two parents).
  final List<String> parentIds;

  /// Display names of linked parents (used by teacher search).
  final List<String> parentNames;

  final String? avatarPath;
  final String? companionPath;
  final int points;
  final int stars;
  final int dailyMinutes;
  final int overallCompletion;
  final int streakDays;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get gradeNumber => normalizeGradeNumber(grade);

  /// Canonical persisted grade id (`grade_1` …), empty when unknown.
  String get gradeId => gradeNumber.isEmpty ? '' : 'grade_$gradeNumber';

  /// Parent-facing grade label (`الصف الأول الابتدائي`), or the raw value.
  String get gradeLabel =>
      StudentGrade.parentTitleForId(gradeId, fallback: grade);

  String get firstName {
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initial {
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) return '؟';
    return trimmed.substring(0, 1);
  }

  /// Combined parent names used by teacher search.
  String get parentSearchText => <String>{
    ...parentNames,
  }.where((String name) => name.trim().isNotEmpty).join(' ');

  bool isLinkedTo(String parentId) => parentIds.contains(parentId);

  StudentModel copyWith({
    String? studentId,
    String? fullName,
    String? username,
    String? loginCode,
    String? grade,
    String? parentLinkCode,
    List<String>? parentIds,
    List<String>? parentNames,
    String? avatarPath,
    String? companionPath,
    int? points,
    int? stars,
    int? dailyMinutes,
    int? overallCompletion,
    int? streakDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudentModel(
      studentId: studentId ?? this.studentId,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      loginCode: loginCode ?? this.loginCode,
      grade: grade ?? this.grade,
      parentLinkCode: parentLinkCode ?? this.parentLinkCode,
      parentIds: parentIds ?? this.parentIds,
      parentNames: parentNames ?? this.parentNames,
      avatarPath: avatarPath ?? this.avatarPath,
      companionPath: companionPath ?? this.companionPath,
      points: points ?? this.points,
      stars: stars ?? this.stars,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      overallCompletion: overallCompletion ?? this.overallCompletion,
      streakDays: streakDays ?? this.streakDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory StudentModel.fromMap(String id, Map<String, dynamic> map) {
    final List<String> parentIds = _asStringList(
      map['parentIds'] ?? map['parent_ids'] ?? map['parentId'],
    );
    final List<String> parentNames = _asStringList(
      map['parentNames'] ?? map['parent_names'] ?? map['parentName'],
    );

    return StudentModel(
      studentId: _asString(
        map['studentId'] ?? map['student_id'] ?? id,
        fallback: id,
      ),
      fullName: _asString(
        map['fullName'] ??
            map['full_name'] ??
            map['name'] ??
            map['displayName'],
      ),
      username: _asString(map['username'] ?? map['userName']),
      loginCode: _asString(
        map['loginCode'] ??
            map['login_code'] ??
            map['code'] ??
            map['studentCode'] ??
            map['student_code'],
      ),
      grade: normalizeGradeNumber(map['grade'] ?? map['selectedLevel']),
      parentLinkCode: _asString(
        map['parentLinkCode'] ??
            map['parent_link_code'] ??
            map['familyCode'] ??
            map['family_code'],
      ).toUpperCase(),
      parentIds: parentIds,
      parentNames: parentNames,
      avatarPath: _asStringOrNull(map['avatarPath'] ?? map['avatarUrl']),
      companionPath: _asStringOrNull(
        map['companionPath'] ?? map['characterPath'] ?? map['characterId'],
      ),
      points: _asInt(map['points']),
      stars: _asInt(map['stars']),
      dailyMinutes: _asInt(map['dailyMinutes'] ?? map['daily_minutes']),
      overallCompletion: _asInt(map['overallCompletion'] ?? map['progress']),
      streakDays: _asInt(map['streakDays'] ?? map['streak']),
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  /// Writes both the new schema and legacy aliases so the existing student
  /// login (`name` + `code`) keeps working unchanged.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'studentId': studentId,
      'fullName': fullName,
      'name': fullName,
      'username': username,
      'loginCode': loginCode,
      'code': loginCode,
      'grade': gradeNumber,
      'selectedLevel': gradeId,
      'parentLinkCode': parentLinkCode,
      'parentIds': parentIds,
      'parentNames': parentNames,
      if (parentNames.isNotEmpty) 'parentName': parentNames.first,
      'avatarPath': avatarPath,
      'avatarUrl': avatarPath,
      'companionPath': companionPath,
      'points': points,
      'stars': stars,
      'dailyMinutes': dailyMinutes,
      'overallCompletion': overallCompletion,
      'streakDays': streakDays,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
    };
  }

  /// Resolves any stored representation (`grade_2`, `2`, `الصف الثاني`) to the
  /// bare grade number; empty string when unknown.
  static String normalizeGradeNumber(Object? value) {
    final StudentGrade? grade = StudentGrade.fromId(value);
    if (grade == null) return '';
    return '${grade.number}';
  }

  static String gradeTitle(Object? grade, {String fallback = ''}) {
    final String number = normalizeGradeNumber(grade);
    if (number.isEmpty) return fallback;
    return StudentGrade.titleForId('grade_$number', fallback: fallback);
  }
}

String _asString(Object? value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? _asStringOrNull(Object? value) {
  final String text = _asString(value);
  return text.isEmpty ? null : text;
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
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
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  return DateTime.tryParse(value?.toString() ?? '');
}
