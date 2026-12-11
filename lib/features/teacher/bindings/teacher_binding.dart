import 'package:get/get.dart';

import '../../../data/models/models.dart';
import '../controllers/teacher_controller.dart';

class TeacherBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<TeacherController>()) return;
    Get.lazyPut<TeacherController>(() {
      // A caller may hand over the signed-in teacher explicitly via
      // `Get.toNamed(AppRoutes.teacherPortal, arguments: teacher)`.
      // Route-created portals require authentication ([TeacherController]
      // restores the persisted session or redirects to teacher login;
      // [TeacherAuthMiddleware] guards the route itself).
      final Object? args = Get.arguments;
      return TeacherController(
        teacher: args is TeacherModel ? args : null,
        requireAuth: true,
      );
    });
  }
}
