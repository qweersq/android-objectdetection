
// providers/auth_provider.dart
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? token;
  String? email;

  bool get isLoggedIn => token != null;

  void setAuth({required String newToken, required String newEmail}) {
    token = newToken;
    email = newEmail;
    notifyListeners();
  }

  void logout() {
    token = null;
    email = null;
    notifyListeners();
  }
}
