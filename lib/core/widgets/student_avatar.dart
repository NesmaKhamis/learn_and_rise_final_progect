import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/app_progress_service.dart';
import '../theme/app_colors.dart';

/// The student's selected character avatar, rendered consistently
/// everywhere (Home, «حسابي», «إنجازاتي», homework headers, Parent cards…).
///
/// Resolution order:
///  1. the live session avatar (`AppProgressService.sessionAvatar`) when
///     [preferSessionAvatar] is true — this is what the avatar selection
///     screen sets, so changing the character updates every avatar on
///     screen immediately;
///  2. [fallbackPath] (typically the Firestore profile `avatarUrl`, or a
///     specific child's avatar in the Parent experience);
///  3. a clean face-icon fallback when nothing has been selected yet or
///     the stored path cannot be loaded — never a hard-coded unrelated
///     character image.
class StudentAvatar extends StatelessWidget {
  const StudentAvatar({
    super.key,
    this.size = 56,
    this.fallbackPath = '',
    this.preferSessionAvatar = true,
    this.backgroundColor,
  });

  /// Diameter of the circular avatar in logical pixels.
  final double size;

  /// Avatar shown when the session has no selection (e.g. Firestore
  /// `avatarUrl` for the linked student).
  final String fallbackPath;

  /// When false, [fallbackPath] wins over the session avatar — used by
  /// the Parent screens, where several children may be listed.
  final bool preferSessionAvatar;

  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final String session = AppProgressService.instance.sessionAvatar.value;
      final String path = preferSessionAvatar && session.isNotEmpty
          ? session
          : fallbackPath;
      return ClipOval(
        child: SizedBox(width: size, height: size, child: _imageFor(path)),
      );
    });
  }

  Widget _imageFor(String path) {
    if (path.isEmpty) return _fallbackIcon();
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: size,
      height: size,
      color:
          backgroundColor ?? ChildColors.primaryOrange.withValues(alpha: 0.12),
      child: Icon(
        Icons.face_rounded,
        size: size * 0.55,
        color: ChildColors.primaryOrange,
      ),
    );
  }
}
