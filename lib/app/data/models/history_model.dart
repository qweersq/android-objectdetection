class HistoryModel {
  final int id;
  final String description;
  final bool isEmergency;
  final DateTime createdAt;
  final Sensor sensor;

  HistoryModel({
    required this.id,
    required this.description,
    required this.isEmergency,
    required this.createdAt,
    required this.sensor,
  });

  // Factory method untuk membuat objek HistoryModel dari JSON
  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id'],
      description: json['description'],
      isEmergency: json['isEmergency'],
      createdAt: DateTime.parse(json['createdAt']),
      sensor: Sensor.fromJson(json['sensor']),
    );
  }

  // Fungsi untuk mengubah objek HistoryModel kembali menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'isEmergency': isEmergency,
      'createdAt': createdAt.toIso8601String(),
      'sensor': sensor.toJson(),
    };
  }
}

class Sensor {
  final int id;
  final String code;
  final bool isDetected;

  Sensor({
    required this.id,
    required this.code,
    required this.isDetected,
  });

  // Factory method untuk membuat objek Sensor dari JSON
  factory Sensor.fromJson(Map<String, dynamic> json) {
    return Sensor(
      id: json['id'],
      code: json['code'],
      isDetected: json['isDetected'],
    );
  }

  // Fungsi untuk mengubah objek Sensor kembali menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'isDetected': isDetected,
    };
  }
}
