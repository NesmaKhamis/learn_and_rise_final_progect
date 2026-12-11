import 'package:get/get.dart';

import '../../../data/services/classroom_service.dart';
import '../controllers/teacher_login_controller.dart';

class TeacherLoginBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<TeacherLoginController>()) return;
    Get.lazyPut<TeacherLoginController>(() {
      final Object? args = Get.arguments;
      return TeacherLoginController(
        classroomService: args is ClassroomService ? args : null,
      );
    });
  }
}
