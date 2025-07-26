class SensorModel {
  int id;
  String code;
  int branchId;
  double latitude;
  double longitude;
  bool isOn;
  bool isDetected;
  DateTime createdAt;
  DateTime updatedAt;
  DateTime? deletedAt;

  SensorModel({
    required this.id,
    required this.code,
    required this.branchId,
    required this.latitude,
    required this.longitude,
    required this.isOn,
    required this.isDetected,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  // Factory method untuk mengubah JSON menjadi SensorModel
  factory SensorModel.fromJson(Map<String, dynamic> json) {
    return SensorModel(
      id: json['id'],
      code: json['code'],
      branchId: json['branch_id'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      isOn: json['isOn'],
      isDetected: json['isDetected'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      deletedAt:
          json['deletedAt'] != null ? DateTime.parse(json['deletedAt']) : null,
    );
  }

  // Method untuk mengubah SensorModel menjadi JSON (jika dibutuhkan)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'branch_id': branchId,
      'latitude': latitude,
      'longitude': longitude,
      'isOn': isOn,
      'isDetected': isDetected,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
}
