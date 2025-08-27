import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:objectdetection_apps/app/data/models/sensor_model.dart'; // Tambahkan import model baru
import 'package:objectdetection_apps/config/config.dart';

class ApiProvider {
  late final Dio _dio;
  
  ApiProvider() {
    _dio = Dio(BaseOptions(baseUrl: AppConfig.baseUrl));
  }
  
  // Fungsi untuk memperbarui base URL jika IP server berubah
  void updateBaseUrl() {
    _dio.options.baseUrl = AppConfig.baseUrl;
    print('🔄 Base URL Dio diperbarui: ${AppConfig.baseUrl}');
  }

  // Mendapatkan data sensor
  Future<Response<List<SensorModel>>> fetchSensorData() async {
    final storage = GetStorage();
    final token = 'Bearer ${storage.read('token')}';

    try {
      Response response = await _dio.get(
        '/api/sensors/token',
        options: Options(headers: {'Authorization': token}),
      );

      if (response.statusCode == 200) {
        List<SensorModel> sensorList = (response.data as List)
            .map((json) => SensorModel.fromJson(json))
            .toList();
        return Response(
          data: sensorList,
          requestOptions: response.requestOptions,
        );
      } else {
        throw Exception('Failed to load sensors');
      }
    } catch (e) {
      print('Error fetching sensor data: $e');
      rethrow;
    }
  }

  // Update status sensor untuk mengubah isDetected menjadi false
  Future<void> updateSensorStatus(int sensorId) async {
    final storage = GetStorage();
    final token = 'Bearer ${storage.read('token')}';

    try {
      await _dio.put(
        '/api/sensor/$sensorId',
        options: Options(headers: {'Authorization': token}),
        data: {'isDetected': false},
      );
    } catch (e) {
      print('Error updating sensor: $e');
      rethrow;
    }
  }

  // Fungsi createHistory
  Future<void> createHistory({
    required int sensorId,
    required String description,
    required String date,
    required String photoUrl,
    required int userId,
    required int branchId,
    required bool isEmergency,
  }) async {
    final token = 'Bearer ${GetStorage().read('token')}';
    try {
      await _dio.post(
        '/api/history',
        options: Options(headers: {'Authorization': token}),
        data: {
          'sensor_id': sensorId,
          'description': description,
          'date': date,
          'photo_url': photoUrl,
          'user_id': userId,
          'branch_id': branchId,
          'isEmergency': isEmergency,
        },
      );
    } catch (e) {
      print('Error creating history: $e');
      rethrow;
    }
  }
}
