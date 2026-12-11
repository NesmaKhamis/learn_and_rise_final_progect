import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/teacher_session.dart';
import '../../routes/app_routes.dart';
import 'controllers/teacher_controller.dart';

/// Route guard for the teacher portal: only an authenticated teacher
/// (persisted [TeacherSession] or an already-authenticated controller)
/// may open it; everyone else is redirected to teacher login.
class TeacherAuthMiddleware extends GetMiddleware {
  TeacherAuthMiddleware() : super(priority: 1);

  @override
  RouteSettings? redirect(String? route) {
    if (TeacherSession.instance.isAuthenticated) return null;
    if (Get.isRegistered<TeacherController>()) {
      try {
        if (Get.find<TeacherController>().isAuthenticated) return null;
      } catch (_) {
        // Controller vanished mid-navigation: fall through to login.
      }
    }
    return const RouteSettings(name: AppRoutes.teacherLogin);
  }
}
