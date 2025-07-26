import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:objectdetection_apps/app/routes/app_pages.dart';
import 'package:objectdetection_apps/services/database_helper.dart';

void checkAndRedirectToBahaya() async {
  // cek in database SQLite
  final dbHelper = DatabaseHelper();
  final user = await dbHelper.getUser();
  final isAlarmActive = user != null && user['isAlarmActive'] == 1;
  final payload = user != null ? user['alarmPayload'] : null;

  if (isAlarmActive) {
    Future.delayed(Duration(milliseconds: 300), () {
      Get.offAllNamed(Routes.BAHAYA, arguments: payload);
    });
  }
}
