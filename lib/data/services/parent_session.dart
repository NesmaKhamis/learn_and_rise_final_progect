import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Stable identity for the signed-in parent.
///
/// The parent experience is protected by a local PIN, so there is not always
/// a Firebase Auth account to use as `parentIds` value. This helper resolves,
/// in order:
///  1. the Firebase Auth uid when a parent signed in that way,
///  2. the persisted local parent id (created once per device),
///  3. a new random local id (`parent-…`) persisted for next launches.
class ParentSession {
  ParentSession({
    String? parentId,
    String? parentName,
    AuthService? authService,
  }) : _parentId = parentId,
       _parentName = parentName,
       _authService = authService ?? AuthService();

  static const String _kParentId = 'parent_uid';
  static const String _kParentName = 'parent_name';

  static final ParentSession instance = ParentSession();

  final AuthService _authService;
  final Random _random = Random();

  String? _parentId;
  String? _parentName;

  String get parentId => _parentId ?? 'parent-local';
  String get parentName => _parentName ?? 'ولي الأمر';

  bool get hasResolvedId => _parentId != null && _parentId!.isNotEmpty;

  /// Resolves (and persists when needed) the current parent identity.
  Future<String> ensure() async {
    if (hasResolvedId) return _parentId!;

    // A real Firebase Auth session is the strongest identity.
    try {
      final String? uid = _authService.currentUserSafely?.uid;
      if (uid != null && uid.isNotEmpty) {
        _parentId = uid;
        _parentName =
            _authService.currentUserSafely?.displayName ?? _parentName;
        return uid;
      }
    } catch (_) {
      // Firebase unavailable (offline/test): continue with the local id.
    }

    final SharedPreferences? prefs = await _prefs();
    String? storedId = prefs?.getString(_kParentId);
    if (storedId == null || storedId.trim().isEmpty) {
      storedId = _generateLocalId();
      await prefs?.setString(_kParentId, storedId);
    }
    _parentId = storedId;
    _parentName = prefs?.getString(_kParentName) ?? _parentName;
    return storedId;
  }

  /// Updates the display name used when linking a child.
  Future<void> updateName(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _parentName = trimmed;
    final SharedPreferences? prefs = await _prefs();
    await prefs?.setString(_kParentName, trimmed);
  }

  String _generateLocalId() {
    final int stamp = DateTime.now().microsecondsSinceEpoch;
    final String salt = _random.nextInt(0xFFFF).toRadixString(16);
    return 'parent-${stamp.toRadixString(36)}-$salt';
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
