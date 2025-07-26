import 'package:flutter/material.dart';
import 'package:objectdetection_apps/services/database_helper.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/init_services.dart';
import 'services/notification_handler.dart';
import 'providers/auth_provider.dart';
import 'app/routes/app_pages.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';

// GlobalKey agar bisa navigate dari notifikasi
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await AppInitializer.init();

  final user = await DatabaseHelper().getUser();
  print("📦 USER from SQLite (Background): $user");

  await NotificationHandlerLocal.handleIncomingMessage(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer.init(isBackground: true);

  // remove user in GetStorage
  final storage = GetStorage();
  storage.remove('user');
  storage.remove('isAlarmActive');
  storage.save();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Delete the database
  await DatabaseHelper().deleteUser();
  await DatabaseHelper().deleteAllPendingAlerts();
  // await DatabaseHelper().deleteDatabaseFile();

  runApp(
    ChangeNotifierProvider(create: (_) => AuthProvider(), child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();

    print('🔔 Inisialisasi Firebase Messaging');
    // checkAndRedirectToBahaya();

    _requestPermission();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📲 [Foreground] Notification: ${message.data}');
      _handleMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🧭 [Opened from Notification] ${message.data}');
      _handleMessage(message);
    });

    _messaging.getInitialMessage().then((message) {
      if (message != null) {
        print('🟢 [Initial Message] ${message.data}');
        _handleMessage(message);
      }
    });
  }

  void _handleMessage(RemoteMessage message) async {
    print('🔔 Handling message: ${message}');
    await NotificationHandlerLocal.handleIncomingMessage(
      message,
      fromForeground: true,
    );
  }

  void _requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Notifikasi diizinkan');
    } else {
      print('⚠️ Notifikasi tidak diizinkan');
    }
  }

  @override
  Widget build(BuildContext context) {
    print("🚀 MyApp build method called");
    return GetMaterialApp(
      navigatorKey: navigatorKey, // ⬅️ ini penting!
      title: 'Object Detection - BINUS',
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes, // pastikan LoginPage tidak pakai const error
    );
  }
}
