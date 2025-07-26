import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';
import '../../../data/providers/api.dart';
import '../../home/controllers/home_controller.dart';
import 'package:objectdetection_apps/services/database_helper.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Fungsi login
  Future<void> loginUser(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        errorMessage.value = "Email dan Password harus diisi";
        return;
      }

      isLoading.value = true;

      // 1. Ambil device_token dari Firebase
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) {
        errorMessage.value = "Gagal mendapatkan device token";
        return;
      }
      print('📱 Device Token: $fcmToken');

      // 2. Kirim device_token ke backend bersama login
      final response = await ApiService().loginUser(email, password, fcmToken);

      if (response != null && response['token'] != null) {
        // 3. Simpan ke SQLite
        await DatabaseHelper().insertUser({
          'user_id': response['user']['id'],
          'email': response['user']['email'],
          'name': response['user']['name'],
          'branch_id': response['user']['branch_id'],
          'token': response['token'],
          'device_token': fcmToken,
        });
        print("✅ User inserted into SQLite database");

        // 4. Simpan ke local storage
        final storage = GetStorage();
        storage.write('token', response['token']);
        storage.write('user', response['user']);
        storage.save();

        if (!Get.isRegistered<HomeController>()) {
          Get.put(HomeController());
        }

        Get.offAllNamed(Routes.HOME);
      } else {
        errorMessage.value = "Email atau Password salah";
      }
    } catch (e) {
      errorMessage.value = "Login gagal. Silakan coba lagi.";
      print("❌ Login error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
