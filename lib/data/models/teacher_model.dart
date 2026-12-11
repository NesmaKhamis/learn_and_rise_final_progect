import 'package:cloud_firestore/cloud_firestore.dart';

import 'student_model.dart';

/// Subject ids shared by teacher profiles and parent notifications.
enum TeacherSubject { arabic, math, science, english }

extension TeacherSubjectX on TeacherSubject {
  String get id => name;

  String get label {
    switch (this) {
      case TeacherSubject.arabic:
        return 'اللغة العربية';
      case TeacherSubject.math:
        return 'الرياضيات';
      case TeacherSubject.science:
        return 'العلوم';
      case TeacherSubject.english:
        return 'اللغة الإنجليزية';
    }
  }

  /// Legacy non-null resolver: unknown/empty values fall back to Arabic for
  /// display purposes only. Prefer [tryFromValue] when the absence of a real
  /// subject must stay visible instead of being silently replaced.
  static TeacherSubject fromValue(Object? value) =>
      tryFromValue(value) ?? TeacherSubject.arabic;

  /// Resolves a stored subject (`math`, `الرياضيات`, …) or returns null when
  /// nothing recognizable was provided. No subject is ever invented here.
  static TeacherSubject? tryFromValue(Object? value) {
    final String raw = value?.toString().trim().toLowerCase() ?? '';
    if (raw.isEmpty) return null;
    for (final TeacherSubject subject in TeacherSubject.values) {
      if (raw == subject.name ||
          raw == subject.label.toLowerCase() ||
          _matchesAlias(raw, subject)) {
        return subject;
      }
    }
    return null;
  }

  static bool _matchesAlias(String raw, TeacherSubject subject) {
    switch (subject) {
      case TeacherSubject.arabic:
        return raw.contains('عرب') || raw.contains('arabic');
      case TeacherSubject.math:
        return raw.contains('رياض') || raw.contains('math');
      case TeacherSubject.science:
        return raw.contains('علوم') || raw.contains('science');
      case TeacherSubject.english:
        return raw.contains('إنجليز') ||
            raw.contains('انجليز') ||
            raw.contains('english');
    }
  }
}

/// A Firestore `teachers` profile: name, one subject and assigned grades.
class TeacherModel {
  const TeacherModel({
    required this.teacherId,
    required this.teacherName,
    this.subject = '',
    this.gradeNumbers = const <String>['1', '2', '3'],
    this.username = '',
    this.loginCode = '',
    this.email = '',
    this.teacherCode = '',
    this.passcode = '',
    this.role = 'teacher',
    this.isActive = true,
    this.avatarPath,
    this.createdAt,
    this.updatedAt,
  });

  final String teacherId;
  final String teacherName;

  /// One of `arabic`, `math`, `science`, `english`.
  final String subject;

  /// Assigned grades as bare numbers (`'1'`, `'2'`, `'3'`).
  final List<String> gradeNumbers;
  final String username;
  final String loginCode;

  /// Firebase Auth email when the teacher signs in with email/password.
  final String email;

  /// Restricted-access teacher code (e.g. `T-MATH-01`) issued by the school;
  /// login requires it together with [passcode]. Never self-registered.
  final String teacherCode;

  /// Secret access code (`passcode`/`secretCode` in Firestore). Legacy
  /// records without it fall back to [loginCode] via [secretCode].
  final String passcode;

  /// Authorization role; only `'teacher'` may enter the portal.
  final String role;

  /// Account status; deactivated teachers cannot sign in.
  final bool isActive;
  final String? avatarPath;

  /// Effective secret code for verification (passcode, else legacy code).
  String get secretCode =>
      passcode.trim().isNotEmpty ? passcode.trim() : loginCode.trim();

  bool get isTeacherRole => role.trim().toLowerCase() == 'teacher';

  /// Strict portal eligibility: teacher role **and** active account.
  bool get canAccessPortal => isTeacherRole && isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TeacherSubject get subjectValue => TeacherSubjectX.fromValue(subject);

  /// `null` while no real subject has been resolved for this profile.
  TeacherSubject? get resolvedSubject => TeacherSubjectX.tryFromValue(subject);

  bool get hasResolvedSubject => resolvedSubject != null;

  String get subjectLabel => resolvedSubject?.label ?? 'المادة غير محددة';

  String get initial {
    final String trimmed = teacherName.trim();
    if (trimmed.isEmpty) return 'م';
    return trimmed.substring(0, 1);
  }

  bool teachesGrade(int grade) => gradeNumbers.contains('$grade');

  TeacherModel copyWith({
    String? teacherId,
    String? teacherName,
    String? subject,
    List<String>? gradeNumbers,
    String? username,
    String? loginCode,
    String? email,
    String? teacherCode,
    String? passcode,
    String? role,
    bool? isActive,
    String? avatarPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TeacherModel(
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      subject: subject ?? this.subject,
      gradeNumbers: gradeNumbers ?? this.gradeNumbers,
      username: username ?? this.username,
      loginCode: loginCode ?? this.loginCode,
      email: email ?? this.email,
      teacherCode: teacherCode ?? this.teacherCode,
      passcode: passcode ?? this.passcode,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      avatarPath: avatarPath ?? this.avatarPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory TeacherModel.fromMap(String id, Map<String, dynamic> map) {
    final List<String> grades = _asGradeNumbers(
      map['gradeNumbers'] ?? map['grades'] ?? map['assignedGrades'],
    );
    return TeacherModel(
      teacherId: _asString(
        map['teacherId'] ?? map['teacher_id'] ?? id,
        fallback: id,
      ),
      teacherName: _asString(
        map['teacherName'] ??
            map['teacher_name'] ??
            map['name'] ??
            map['displayName'],
        fallback: 'المعلم',
      ),
      subject:
          TeacherSubjectX.tryFromValue(
            map['subject'] ?? map['subjectId'] ?? map['specialization'],
          )?.name ??
          '',
      gradeNumbers: grades.isEmpty ? const <String>['1', '2', '3'] : grades,
      username: _asString(map['username'] ?? map['userName']),
      loginCode: _asString(
        map['loginCode'] ?? map['login_code'] ?? map['code'],
      ),
      email: _asString(map['email']),
      teacherCode: _asString(
        map['teacherCode'] ?? map['teacher_code'],
      ).toUpperCase(),
      passcode: _asString(
        map['passcode'] ??
            map['secretCode'] ??
            map['passCode'] ??
            map['secret_code'],
      ),
      // Legacy records predate the role field and live in `teachers`, so a
      // missing role means teacher; an explicit non-teacher role is kept
      // verbatim and fails the strict portal check.
      role: _asString(map['role'], fallback: 'teacher'),
      isActive: _asActive(map['isActive'] ?? map['active'] ?? map['status']),
      avatarPath: _asStringOrNull(map['avatarPath'] ?? map['avatarUrl']),
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'teacherId': teacherId,
      'teacherName': teacherName,
      'name': teacherName,
      'subject': subjectValue.name,
      'gradeNumbers': gradeNumbers,
      'grades': gradeNumbers,
      'username': username,
      'loginCode': loginCode,
      'code': loginCode,
      'email': email,
      'teacherCode': teacherCode,
      'passcode': passcode,
      'secretCode': secretCode,
      'role': role,
      'isActive': isActive,
      'avatarUrl': avatarPath,
      'avatarPath': avatarPath,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
    };
  }

  /// The school's initial teacher accounts, auto-seeded into Firestore
  /// `teachers` at startup (see `FirestoreSeedService`) so nobody has to
  /// create these documents manually in the Firebase Console. Each entry
  /// is an active teacher (`role: 'teacher'`, `isActive: true`) assigned
  /// to grades 1–3 with its restricted Teacher Code + Secret Code.
  static List<TeacherModel> get defaultSeedTeachers => const <TeacherModel>[
    TeacherModel(
      teacherId: 'teacher-math',
      teacherName: 'أ. نسمة خميس',
      subject: 'math',
      gradeNumbers: <String>['1', '2', '3'],
      teacherCode: 'T-MATH-01',
      passcode: '1234',
      role: 'teacher',
      isActive: true,
    ),
    TeacherModel(
      teacherId: 'teacher-arabic',
      teacherName: 'أ. سارة علي',
      subject: 'arabic',
      gradeNumbers: <String>['1', '2', '3'],
      teacherCode: 'T-AR-01',
      passcode: '1234',
      role: 'teacher',
      isActive: true,
    ),
    TeacherModel(
      teacherId: 'teacher-science',
      teacherName: 'أ. منى سعيد',
      subject: 'science',
      gradeNumbers: <String>['1', '2', '3'],
      teacherCode: 'T-SCI-01',
      passcode: '1234',
      role: 'teacher',
      isActive: true,
    ),
    TeacherModel(
      teacherId: 'teacher-english',
      teacherName: 'أ. ريم حسن',
      subject: 'english',
      gradeNumbers: <String>['1', '2', '3'],
      teacherCode: 'T-EN-01',
      passcode: '1234',
      role: 'teacher',
      isActive: true,
    ),
  ];

  /// Default seed teachers not yet present in [existing] (matched by
  /// teacher code or document id) — the idempotency rule for auto-seeding.
  static List<TeacherModel> missingDefaultTeachers(
    Iterable<TeacherModel> existing,
  ) {
    final Set<String> codes = existing
        .map((TeacherModel t) => t.teacherCode.trim().toUpperCase())
        .toSet();
    final Set<String> ids = existing
        .map((TeacherModel t) => t.teacherId.trim())
        .toSet();
    return defaultSeedTeachers
        .where(
          (TeacherModel t) =>
              !codes.contains(t.teacherCode.toUpperCase()) &&
              !ids.contains(t.teacherId),
        )
        .toList(growable: false);
  }

  /// Offline/empty-state profile so the teacher portal is never blank.
  ///
  /// The name is intentionally neutral (no hardcoded personal identity), while
  /// [subject] lets the caller seed the real subject of the signed-in teacher.
  static TeacherModel demo({String? teacherName, String? subject}) {
    final String name = (teacherName ?? '').trim();
    return TeacherModel(
      teacherId: 'teacher-demo',
      teacherName: name.isEmpty ? 'المعلم' : name,
      // No invented subject: stays unspecified until a real profile or an
      // explicit selection provides one (math/science/arabic/english).
      subject: TeacherSubjectX.tryFromValue(subject)?.name ?? '',
      gradeNumbers: const <String>['1', '2', '3'],
    );
  }

  static List<String> _asGradeNumbers(Object? value) {
    final Iterable<dynamic> raw;
    if (value is Iterable) {
      raw = value;
    } else if (value == null) {
      raw = const <dynamic>[];
    } else {
      raw = value.toString().split(RegExp(r'[,،\s]+'));
    }
    final Set<String> numbers = <String>{};
    for (final dynamic item in raw) {
      final String number = StudentModel.normalizeGradeNumber(item);
      if (number.isNotEmpty) numbers.add(number);
    }
    final List<String> sorted = numbers.toList()..sort();
    return sorted;
  }
}

/// Parses account status from bool/num/string representations
/// (`active`/`enabled`/`true` → true; `inactive`/`disabled`/`suspended`
/// → false). Missing status defaults to active for legacy records.
bool _asActive(Object? value) {
  if (value == null) return true;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final String text = value.toString().trim().toLowerCase();
  if (<String>{
    'inactive',
    'disabled',
    'suspended',
    'false',
    '0',
  }.contains(text)) {
    return false;
  }
  return true;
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

DateTime? _asDateTime(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.tryParse(value?.toString() ?? '');
}
