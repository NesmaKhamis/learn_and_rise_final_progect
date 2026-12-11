import 'package:get/get.dart';

import '../controllers/parent_gate_controller.dart';

class ParentGateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParentGateController>(() => ParentGateController());
  }
}
