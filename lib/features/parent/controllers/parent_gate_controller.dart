import 'package:get/get.dart';

import '../../../core/routing/app_routes.dart';

/// Reactive state for the parent security gate.
class ParentGateController extends GetxController {
  static const String demoPin = '1234';
  static const int pinLength = 4;

  final RxString pin = ''.obs;
  final RxBool isVerifying = false.obs;
  final RxBool hasError = false.obs;

  void addDigit(String digit) {
    if (isVerifying.value || pin.value.length >= pinLength) return;
    hasError.value = false;
    pin.value = '${pin.value}$digit';
    if (pin.value.length == pinLength) {
      _verifyPin();
    }
  }

  void removeLastDigit() {
    if (isVerifying.value || pin.value.isEmpty) return;
    hasError.value = false;
    pin.value = pin.value.substring(0, pin.value.length - 1);
  }

  Future<void> _verifyPin() async {
    isVerifying.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));

    if (pin.value == demoPin) {
      Get.offNamed(AppRoutes.parentDashboard);
    } else {
      hasError.value = true;
      pin.value = '';
    }
    isVerifying.value = false;
  }

  /// Used after a successful Google sign-in.
  void continueToDashboard() {
    Get.offNamed(AppRoutes.parentDashboard);
  }
}
