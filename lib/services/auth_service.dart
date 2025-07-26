import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthService {
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final baseUrl = dotenv.env['API_URL'];
      if (baseUrl == null) throw Exception("API_URL tidak tersedia di .env");

      final url = Uri.parse('$baseUrl/mobile/login');
      final response = await http.post(
        url,
        body: {'email': email, 'password': password},
      );
      print("Mengirim request ke: $url");
      print(
        "Dengan body: ${jsonEncode({'email': email, 'password': password})}",
      );
      print("Status code: ${response.statusCode}");
      print("Response dari server: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final data = jsonDecode(response.body);
        throw Exception("Login gagal (${data['message']})");
      }
    } catch (e) {
      throw Exception("Terjadi kesalahan: $e");
    }
  }
}
