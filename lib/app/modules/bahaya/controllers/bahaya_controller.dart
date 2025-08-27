import 'package:get/get.dart';
import 'package:objectdetection_apps/config/config.dart';
import 'package:objectdetection_apps/services/alarm_audio_handler.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';
import 'package:objectdetection_apps/services/database_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart';
import 'dart:convert';

class BahayaController extends GetxController {
  var isLoading = false.obs;
  var activeSensorInfo = ''.obs;

  final picker = ImagePicker();

  File? selectedImage;
  String? description;

  @override
  void onInit() {
    super.onInit();
    print("✅ Masuk halaman Bahaya, nyalakan alarm");
    alarmHandler.startAlarm();

    // Cek status audio setelah beberapa detik untuk debugging
    Future.delayed(const Duration(seconds: 3), () {
      alarmHandler.checkAudioStatus();
    });

    loadActiveSensor(); // Load data sensor aktif
  }

  @override
  void onReady() {
    super.onReady();
    // Refresh data sensor aktif saat halaman siap
    loadActiveSensor();
  }

  @override
  void onClose() {
    print("❌ Keluar dari halaman Bahaya, matikan alarm");
    alarmHandler.stopAlarm();
    super.onClose();
  }

  // Fungsi untuk mengambil data sensor aktif dari SQLite
  Future<void> loadActiveSensor() async {
    try {
      final user = await DatabaseHelper().getUser();
      final activeSensorId = user?['sensor_id'];

      if (activeSensorId != null && activeSensorId != -1) {
        // Coba ambil info sensor dari pending alerts
        final pendingAlerts = await DatabaseHelper().getPendingAlerts();
        final activeAlert = pendingAlerts.firstWhere(
          (alert) => alert['sensor_id'] == activeSensorId,
          orElse: () => <String, dynamic>{},
        );

        if (activeAlert.isNotEmpty) {
          activeSensorInfo.value = getSensorInfo(activeAlert);
        } else {
          activeSensorInfo.value = 'Sensor $activeSensorId';
        }

        print("📥 Loaded active sensor: ${activeSensorInfo.value}");
      } else {
        activeSensorInfo.value = '';
        print("📥 No active sensor found");
      }
    } catch (e) {
      print("❌ Error loading active sensor: $e");
    }
  }

  // Fungsi untuk mendapatkan sensor info dari payload
  String getSensorInfo(Map<String, dynamic> alert) {
    try {
      final payload = json.decode(alert['payload']);
      // Coba ambil sensor_code dari payload, jika tidak ada gunakan sensor_id
      return payload['sensor_code'] ??
          payload['sensor_name'] ??
          'Sensor ${alert['sensor_id']}';
    } catch (e) {
      return 'Sensor ${alert['sensor_id']}';
    }
  }

  // Fungsi untuk mendapatkan waktu dari created_at
  DateTime getAlertTime(Map<String, dynamic> alert) {
    try {
      return DateTime.parse(alert['created_at']);
    } catch (e) {
      return DateTime.now();
    }
  }

  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      selectedImage = File(pickedFile.path);
    }
  }

  Future<void> submitHistory() async {
    if (description == null || description!.isEmpty) {
      Get.snackbar('Gagal', 'Keterangan harus diisi.');
      return;
    }

    if (selectedImage == null) {
      Get.snackbar('Gagal', 'Foto harus diunggah.');
      return;
    }
    isLoading.value = true;

    try {
      final user = await DatabaseHelper().getUser();
      final sensorId = user?['sensor_id']; // dari payload
      final userId = user?['user_id'];
      final branchId = user?['branch_id'];
      final now = DateTime.now().toIso8601String();
      final baseUrl = AppConfig.baseUrl;
      final token = user?['token'];

      var uri = Uri.parse('$baseUrl/api/history');

      var request = http.MultipartRequest('POST', uri)
        ..fields['sensor_id'] = sensorId.toString()
        ..fields['description'] = description ?? ''
        ..fields['date'] = now
        ..fields['user_id'] = userId.toString()
        ..fields['branch_id'] = branchId.toString()
        ..fields['is_emergency'] = 'true'
        ..headers['Authorization'] = 'Bearer $token';

      print(
        "📦 Mengirim data history: "
        "sensor_id=$sensorId, "
        "description=${description ?? ''}, "
        "date=$now, "
        "user_id=$userId, "
        "branch_id=$branchId",
      );

      if (selectedImage != null) {
        final mimeType = lookupMimeType(selectedImage!.path)!.split('/');
        request.files.add(
          await http.MultipartFile.fromPath(
            'photo_url',
            selectedImage!.path,
            contentType: MediaType(mimeType[0], mimeType[1]),
            filename: basename(selectedImage!.path),
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("📨 Status: ${response.statusCode}");
      print("📨 Body: $responseBody");

      isLoading.value = false;

      if (response.statusCode == 200 || response.statusCode == 201) {
        await DatabaseHelper().deletePendingAlertBySensor(sensorId);
        print("✅ History submitted");
        // Refresh data sensor aktif setelah berhasil submit
        await loadActiveSensor();
        await handleHeningkan(); // matikan alarm & kembali
      } else {
        print("❌ Gagal submit history. Status: ${response.statusCode}");
        Get.snackbar('Gagal', 'Gagal mengirim data ke server.');
      }
    } catch (e) {
      isLoading.value = false;
      print("❌ Error saat submit history: $e");
      Get.snackbar('Error', 'Terjadi kesalahan saat mengirim data.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> handleHeningkan() async {
    await DatabaseHelper().updateUserField('isAlarmActive', 0);
    await DatabaseHelper().updateUserField('sensor_id', -1);

    // Ambil antrian berikutnya
    /// This block of code is handling the process of getting the next pending alert from the database and
    /// updating the active sensor accordingly. Here's a breakdown of what it does:
    final nextAlert = await DatabaseHelper().getNextPendingAlert();
    print("📥 Antrian berikutnya: $nextAlert");
    if (nextAlert != null) {
      // Update sensor aktif & ke halaman bahaya lagi
      await DatabaseHelper().updateUserField(
        'sensor_id',
        nextAlert['sensor_id'],
      );
      // Refresh data sensor aktif
      await loadActiveSensor();
      Get.back();
    } else {
      // Antrian habis, reset alarm
      await DatabaseHelper().updateUserField('isAlarmActive', 0);
      await DatabaseHelper().updateUserField('sensor_id', null);
      Get.offAllNamed(Routes.HOME);
    }
  }
}
