import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:objectdetection_apps/config/config.dart';

class ApiService {
  Future<Map<String, dynamic>?> loginUser(
    String email,
    String password,
    String deviceToken,
  ) async {
    const baseUrl = AppConfig.baseUrl;
    final url = Uri.parse('$baseUrl/api/mobile/login');

    print('Attempting to log in with email: $email $password');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_token': deviceToken,
          'device_type': 'android',
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Login failed with status code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error during login: $e');
      return null;
    }
  }
}
