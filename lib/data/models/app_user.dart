import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    required this.role,
    required this.selectedLevel,
    required this.points,
    required this.stars,
    required this.badges,
    this.avatarUrl,
    this.parentId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String displayName;
  final String email;
  final String role;
  final String selectedLevel;

  /// Alias of [selectedLevel]; Firestore stores the chosen grade under
  /// both `selectedLevel` and `grade`.
  String get grade => selectedLevel;
  final int points;
  final int stars;
  final int badges;
  final String? avatarUrl;
  final String? parentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      displayName: (map['displayName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'student',
      selectedLevel: (map['selectedLevel'] ?? map['grade'])?.toString() ?? '',
      points: _asInt(map['points']),
      stars: _asInt(map['stars']),
      badges: _asInt(map['badges']),
      avatarUrl: map['avatarUrl'] as String?,
      parentId: map['parentId'] as String?,
      createdAt: _asDateTime(map['createdAt']),
      updatedAt: _asDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'displayName': displayName,
      'email': email,
      'role': role,
      'selectedLevel': selectedLevel,
      'grade': selectedLevel,
      'points': points,
      'stars': stars,
      'badges': badges,
      'avatarUrl': avatarUrl,
      'parentId': parentId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  AppUser copyWith({
    String? id,
    String? displayName,
    String? email,
    String? role,
    String? selectedLevel,
    int? points,
    int? stars,
    int? badges,
    String? avatarUrl,
    String? parentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      role: role ?? this.role,
      selectedLevel: selectedLevel ?? this.selectedLevel,
      points: points ?? this.points,
      stars: stars ?? this.stars,
      badges: badges ?? this.badges,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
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
