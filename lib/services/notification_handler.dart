import 'dart:convert';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:objectdetection_apps/app/modules/home/controllers/home_controller.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';
import 'package:objectdetection_apps/services/alarm_audio_handler.dart';
import 'package:objectdetection_apps/services/database_helper.dart';

class NotificationHandlerLocal {
  /// Cek apakah user login dan branch cocok
  static Future<bool> isValidForUser(RemoteMessage message) async {
    final dbHelper = DatabaseHelper();
    final user = await dbHelper.getUser();
    print('📦 USER from SQLite: $user');

    if (user == null) {
      print('🚫 User belum login atau data tidak valid.');
      return false;
    }

    final data = message.data;
    if (!data.containsKey('branch_id')) {
      print('🚫 Payload tidak mengandung branch_id.');
      return false;
    }

    final int userBranch = user['branch_id'];
    final int payloadBranch = int.tryParse(data['branch_id'].toString()) ?? -1;
    final int sensorId = int.tryParse(data['sensor_id'].toString()) ?? -1;

    print('🔎 Validasi branch: user=$userBranch | payload=$payloadBranch');

    if (userBranch == payloadBranch) {
      print('✅ Branch cocok: user=$userBranch | payload=$payloadBranch');
      return true;
    } else {
      print('🚫 Branch tidak cocok: user=$userBranch | payload=$payloadBranch');
      return false;
    }
  }

  /// Buat notifikasi alarm
  static Future<void> showAlarmNotification({String? message}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 1,
        channelKey: 'alarm2_channel',
        title: '🚨 Alarm Detected!',
        body: message ?? 'Sensor mendeteksi gerakan mencurigakan!',
        criticalAlert: true,
        locked: true,
        autoDismissible: true,
        wakeUpScreen: true,
        fullScreenIntent: true,
        displayOnBackground: true,
        displayOnForeground: true,
        category: NotificationCategory.Alarm,
        customSound: 'resource://raw/alarm',
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'STOP_ALARM',
          label: 'Matikan Alarm',
          autoDismissible: true,
        ),
      ],
    );
  }

  /// Handler utama yang bisa dipakai di background & foreground
  static Future<void> handleIncomingMessage(
    RemoteMessage message, {
    bool fromForeground = false,
  }) async {
    if (!await isValidForUser(message)) {
      print('🚫 Notifikasi tidak valid untuk user ini.');
      return;
    }

    final sensorId = int.tryParse(message.data['sensor_id'] ?? '');
    if (sensorId == null) return;

    final user = await DatabaseHelper().getUser();

    final isAlarmActive = user?['isAlarmActive'] == 1;
    final activeSensorId = user?['sensor_id'];

    if (isAlarmActive) {
      if (activeSensorId == sensorId) {
        print('🚫 Sensor $sensorId sudah aktif dan masih dalam penanganan.');
        return;
      } else {
        // Cek apakah sensor ini sudah ada di antrian
        final pendingAlerts = await DatabaseHelper().getPendingAlerts();
        final isAlreadyQueued = pendingAlerts.any((alert) {
          final existingSensorId = int.tryParse(alert['sensor_id'].toString());
          return existingSensorId == sensorId;
        });

        if (isAlreadyQueued) {
          print('🔁 Sensor $sensorId sudah ada di antrian. Skip.');
          return;
        }

        // Sensor berbeda & belum ada di antrian → masukkan
        await DatabaseHelper().insertPendingAlert({
          'sensor_id': sensorId,
          'payload': json.encode(message.data),
          'created_at': DateTime.now().toIso8601String(),
        });

        print('📥 Sensor $sensorId ditambahkan ke antrian.');
        return;
      }
    }

    // Tandai alarm aktif dan set sensor_id
    await DatabaseHelper().updateUserField('isAlarmActive', 1);
    await DatabaseHelper().updateUserField('sensor_id', sensorId);

    // Tidak ada alarm aktif → mulai alarm
    if (fromForeground) {
      Get.toNamed(Routes.BAHAYA, arguments: message.data);
    } else {
      await showAlarmNotification(message: message.data['message']);
    }
  }
}
