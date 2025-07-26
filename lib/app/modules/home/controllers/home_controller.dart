import 'dart:async';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:objectdetection_apps/app/data/models/sensor_model.dart';
import 'package:objectdetection_apps/services/database_helper.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';

class HomeController extends GetxController {
  Timer? _alarmTimer;
  RxList<SensorModel> sensorDetectedList = <SensorModel>[].obs;
  RxBool isAlarmTriggered = false.obs;
  RxBool isLoading = true.obs;

  final storage = GetStorage();

  Map<String, dynamic> get user => storage.read('user') ?? {};
  String get userName => user['name'] ?? 'User';
  String get userEmail => user['email'] ?? 'Email';
  String get userBranch => user['branch'] ?? 'Branch';
  String get userRole => user['role'] ?? 'Role';

  /// In the provided Dart code snippet, `RxBool isAlreadyRedirected = false.obs;` is defining a
  /// reactive boolean variable using GetX library in Dart.
  // RxBool isAlreadyRedirected = false.obs;

  @override
  void onInit() {
    super.onInit();
    print("✅ HomeController initialized");
    startAlarmWatcher(); // Mulai watcher alarm di sini
  }

  @override
  void onClose() {
    _alarmTimer?.cancel();
    super.onClose();
  }

  // void trueRedirectedFlag() {
  //   isAlreadyRedirected.value = true;
  // }

  // void resetRedirectFlag() {
  //   isAlreadyRedirected.value = false;
  // }

  void startAlarmWatcher() {
    _alarmTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      // print("IsAlreadyRedirected: ${isAlreadyRedirected.value}");
      // if (isAlreadyRedirected.value) return;

      final user = await DatabaseHelper().getUser();
      if (user != null && user['isAlarmActive'] == 1) {
        print('🚨 Alarm aktif, redirect ke halaman BAHAYA');
        Get.toNamed(Routes.BAHAYA);
      }
    });
  }

  Future<void> logout() async {
    await DatabaseHelper().deleteUser();
    storage.erase();
    Get.offAllNamed(Routes.LOGIN); // Pastikan route login sudah didefinisikan
  }
}
