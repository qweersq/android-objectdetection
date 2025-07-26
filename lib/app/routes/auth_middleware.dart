import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import './app_pages.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final token = GetStorage().read('token');
    if (token == null || token == '') {
      return const RouteSettings(name: Routes.LOGIN);
    }
    return null; // lanjut ke route aslinya
  }
}
