import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import 'home_page.dart';

import 'package:awesome_notifications/awesome_notifications.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

void testAlarmNotification() {
  AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: 999, // ID unik
      channelKey: 'alarm2_channel', // pastikan sama dengan di main.dart
      title: '🚨 Tes Alarm Aktif!',
      body: 'Ini adalah contoh alarm dengan suara custom',
      criticalAlert: true,
      locked: true,
      notificationLayout: NotificationLayout.Default,
    ),
    actionButtons: [
      NotificationActionButton(key: 'STOP_ALARM', label: 'Matikan Alarm'),
    ],
  );
  print('🔔 Notifikasi alarm dikirim');
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool loading = false;

  void handleLogin() async {
    print("handleLogin called");
    setState(() => loading = true);

    try {
      print(
        "Attempting to login with email: ${_email.text} and password: ${_password.text}",
      );
      final result = await AuthService().login(_email.text, _password.text);
      print("Login result: $result");
      if (result != null) {
        Provider.of<AuthProvider>(
          context,
          listen: false,
        ).setAuth(newToken: result['token'], newEmail: result['user']['email']);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
        );
      } else {
        showError("Login gagal, coba periksa email dan password.");
      }
    } catch (e) {
      print("Error during login: $e");
      showError(e.toString());
    }

    setState(() => loading = false); // <- tombol bisa diklik lagi
  }

  void showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _email,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : handleLogin,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Login"),
            ),
            ElevatedButton.icon(
              onPressed: testAlarmNotification,
              icon: const Icon(Icons.alarm),
              label: const Text("Tes Notifikasi Alarm 🔊"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
