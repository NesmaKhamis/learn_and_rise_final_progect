import 'package:get/get.dart';

import '../../../data/services/app_progress_service.dart';

class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.title,
    required this.fullBodyPath,
    required this.avatarPath,
  });

  final int id;

  /// Companion title shown prominently in the preview (e.g. «مستكشف
  /// الكتب»). Companions deliberately have no personal-name labels
  /// anywhere in the picker.
  final String title;
  final String fullBodyPath;
  final String avatarPath;
}

/// Lightweight reactive state for the avatar picker.
class AvatarSelectionController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isSaving = false.obs;

  static const List<AvatarOption> avatars = <AvatarOption>[
    AvatarOption(
      id: 0,
      title: 'مستكشف الكتب',
      fullBodyPath: 'assets/images/B1.png',
      avatarPath: 'assets/images/A1.png',
    ),
    AvatarOption(
      id: 1,
      title: 'نجمة الرياضيات',
      fullBodyPath: 'assets/images/G1.png',
      avatarPath: 'assets/images/A2.png',
    ),
    AvatarOption(
      id: 2,
      title: 'بطل العلوم',
      fullBodyPath: 'assets/images/B2.png',
      avatarPath: 'assets/images/A3.png',
    ),
    AvatarOption(
      id: 3,
      title: 'صديقة الحروف',
      fullBodyPath: 'assets/images/G2.png',
      avatarPath: 'assets/images/A4.png',
    ),
    AvatarOption(
      id: 4,
      title: 'فارس الأرقام',
      fullBodyPath: 'assets/images/B3.png',
      avatarPath: 'assets/images/A5.png',
    ),
    AvatarOption(
      id: 5,
      title: 'ملكة الإبداع',
      fullBodyPath: 'assets/images/G3.png',
      avatarPath: 'assets/images/A6.png',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    // When reopened to change the character (e.g. from «حسابي»), start
    // from the currently selected character.
    final String current = AppProgressService.instance.sessionAvatar.value;
    final int index = avatars.indexWhere(
      (AvatarOption option) => option.avatarPath == current,
    );
    if (index >= 0) selectedIndex.value = index;
  }

  AvatarOption get selected => avatars[selectedIndex.value];

  /// Title of the currently selected companion (preview headline).
  String get selectedTitle => selected.title;

  void select(int index) {
    if (index < 0 || index >= avatars.length) return;
    if (selectedIndex.value == index) return;
    selectedIndex.value = index;
  }
}
