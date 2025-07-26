import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:objectdetection_apps/services/database_helper.dart';
import '../firebase_options.dart';

class AppInitializer {
  static Future<void> init({bool isBackground = false}) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await GetStorage.init();

    if (isBackground) {
      await _printFCMToken(); // optional
      await _initNotificationChannel();
    } else {
      await _initNotificationChannel();
      await _loadEnv();
      await _printFCMToken();
      await _actionStream();
    }
  }

  static Future<void> _initNotificationChannel() async {
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: 'alarm2_channel',
        channelName: 'Alarm Notifications',
        channelDescription: 'Notifikasi dari sistem alarm',
        importance: NotificationImportance.Max,
        criticalAlerts: true,
        locked: true,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        onlyAlertOnce: false,
        defaultRingtoneType: DefaultRingtoneType.Alarm,
        soundSource: 'resource://raw/alarm',
      ),
    ], debug: true);
  }

  static Future<void> _actionStream() async {
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  static Future<void> _loadEnv() async {
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      print("⚠️ Gagal load .env: $e");
    }
  }

  static Future<void> _printFCMToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        print('📱 Device Token: $token');
        await DatabaseHelper().updateDeviceToken(token);
        print('💾 Token FCM disimpan ke SQLite');
      } else {
        print('⚠️ Gagal ambil token FCM');
      }
    } catch (e) {
      print('❌ Error simpan device token: $e');
    }
  }
}

// ✅ Callback global function (di luar class/fungsi lain)
Future<void> onActionReceivedMethod(ReceivedAction action) async {
  print(
    '🔔 Notif action received: ${action.buttonKeyPressed}, payload: ${action.payload}',
  );

  // update isAlarmActive di sqlite
  await DatabaseHelper().updateUserField('isAlarmActive', 1);
  await DatabaseHelper().updateUserField('alarmPayload', action.payload);

  final storage = GetStorage();
  storage.write('isAlarmActive', true);
  storage.write('alarmPayload', action.payload);

  print("🔕 Alarm diaktifkan, data alarm disimpan di SQLite");
  print(
    "Storage: isAlarmActive=${storage.read('isAlarmActive')}, payload=${storage.read('alarmPayload')}",
  );

  // if (action.buttonKeyPressed == 'STOP_ALARM') {
  //   alarmHandler.stopAlarm();
  //   AwesomeNotifications().dismiss(action.id!);
  //   Get.offAllNamed(Routes.HOME);
  // } else {
  //   alarmHandler.startAlarm();
  //   Get.toNamed(Routes.BAHAYA, arguments: action.payload);
  // }
}
