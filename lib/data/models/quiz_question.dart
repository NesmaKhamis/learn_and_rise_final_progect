import 'package:cloud_firestore/cloud_firestore.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.subjectId,
    required this.parentId,
    required this.parentType,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.type,
    this.grade = '',
    this.explanation,
    this.imageUrl,
    this.promptStyle,
    this.blankPrefix,
    this.blankSuffix,
    this.assetImagePath,
    this.order = 0,
    this.createdAt,
  });

  final String id;
  final String subjectId;
  final String parentId;
  final String parentType;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String type;

  /// Owning grade id (`grade_1`/`grade_2`/`grade_3`); empty for legacy
  /// documents seeded before per-grade content existed.
  final String grade;
  final String? explanation;
  final String? imageUrl;
  final String? promptStyle;
  final String? blankPrefix;
  final String? blankSuffix;
  final String? assetImagePath;
  final int order;
  final DateTime? createdAt;

  String get resolvedBlankPrefix => blankPrefix ?? _derivedBlankPrefix ?? '';
  String get resolvedBlankSuffix => blankSuffix ?? _derivedBlankSuffix ?? '';

  bool get usesFillInBlankPrompt =>
      (promptStyle == 'fill_in_blank' || _hasDerivedBlankSegments) &&
      (resolvedBlankPrefix.isNotEmpty ||
          resolvedBlankSuffix.isNotEmpty ||
          (assetImagePath?.isNotEmpty ?? false));

  bool get _hasDerivedBlankSegments =>
      _derivedBlankPrefix != null || _derivedBlankSuffix != null;

  String? get _derivedBlankPrefix => _extractBlankSegments().$1;
  String? get _derivedBlankSuffix => _extractBlankSegments().$2;

  (String?, String?) _extractBlankSegments() {
    final RegExpMatch? match = RegExp('"([^"]*_[^"]*)"').firstMatch(question);
    if (match == null) return (null, null);

    final String maskedWord = match.group(1) ?? '';
    final int blankIndex = maskedWord.indexOf('_');
    if (blankIndex == -1) return (null, null);

    return (
      maskedWord.substring(0, blankIndex),
      maskedWord.substring(blankIndex + 1),
    );
  }

  factory QuizQuestion.fromMap(String id, Map<String, dynamic> map) {
    return QuizQuestion(
      id: id,
      subjectId: (map['subjectId'] as String?) ?? '',
      parentId: (map['parentId'] as String?) ?? '',
      parentType: (map['parentType'] as String?) ?? 'quiz',
      question: (map['question'] as String?) ?? '',
      options: _asStringList(map['options']),
      correctAnswer: (map['correctAnswer'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'multiple_choice',
      grade: (map['grade'] as String?) ?? '',
      explanation: map['explanation'] as String?,
      imageUrl: map['imageUrl'] as String?,
      promptStyle: map['promptStyle'] as String?,
      blankPrefix: map['blankPrefix'] as String?,
      blankSuffix: map['blankSuffix'] as String?,
      assetImagePath: map['assetImagePath'] as String?,
      order: _asInt(map['order']),
      createdAt: _asDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'subjectId': subjectId,
      'parentId': parentId,
      'parentType': parentType,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'type': type,
      'grade': grade,
      'explanation': explanation,
      'imageUrl': imageUrl,
      'promptStyle': promptStyle,
      'blankPrefix': blankPrefix,
      'blankSuffix': blankSuffix,
      'assetImagePath': assetImagePath,
      'order': order,
      'createdAt': createdAt,
    };
  }
}

List<String> _asStringList(dynamic value) {
  if (value is List) return value.map((item) => item.toString()).toList();
  return const <String>[];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return 0;
}

DateTime? _asDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
