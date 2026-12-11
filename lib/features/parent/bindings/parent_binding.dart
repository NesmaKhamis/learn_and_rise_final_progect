import 'package:get/get.dart';

import '../controllers/parent_controller.dart';

/// Ensures one shared [ParentController] powers every parent tab.
///
/// The controller is registered as permanent so switching tabs with
/// `Get.offNamed` keeps the selected child, filters, and edits alive.
class ParentBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ParentController>()) {
      Get.put<ParentController>(ParentController(), permanent: true);
    }
  }
}
