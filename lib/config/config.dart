import 'package:get_storage/get_storage.dart';

class AppConfig {
  static const String defaultBaseUrl = 'http://10.39.48.216:3003'; // Default IP

  // Fungsi untuk mendapatkan base URL dari storage atau default
  static String get baseUrl {
    final box = GetStorage();
    final storedIp = box.read('server_ip');

    if (storedIp != null && storedIp.isNotEmpty) {
      // Jika ada IP yang tersimpan, gunakan itu
      return 'http://$storedIp:3003';
    } else {
      // Jika tidak ada, gunakan default
      return defaultBaseUrl;
    }
  }

  // Fungsi untuk menyimpan IP server
  static Future<void> setServerIp(String ip) async {
    final box = GetStorage();
    await box.write('server_ip', ip);
    print('✅ Server IP disimpan: $ip');
  }

  // Fungsi untuk mendapatkan IP server yang tersimpan
  static String? getServerIp() {
    final box = GetStorage();
    return box.read('server_ip');
  }

  // Fungsi untuk reset ke default IP
  static Future<void> resetToDefaultIp() async {
    final box = GetStorage();
    await box.remove('server_ip');
    print('🔄 Server IP direset ke default');
  }

  // Fungsi untuk mengecek apakah menggunakan IP custom
  static bool isUsingCustomIp() {
    final box = GetStorage();
    final storedIp = box.read('server_ip');
    return storedIp != null && storedIp.isNotEmpty;
  }
}
