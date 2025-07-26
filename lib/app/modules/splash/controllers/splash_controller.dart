import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    Future.delayed(Duration(seconds: 3), () {
      Get.offAllNamed(Routes.LOGIN);
    });
  }

  void onClickTest() {
    print("SplashController: onClickTest called");
    // Logika tambahan jika diperlukan
    Get.snackbar(
      "Test Button",
      "Tombol berhasil ditekan!",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  @override
  void onReady() {
    super.onReady();
    print("✨ SplashController ready"); // Log saat controller sudah siap
  }

  @override
  void onClose() {
    super.onClose();
    print("🗑️ SplashController closed"); // Log saat controller ditutup
  }
}
