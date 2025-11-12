class GpsDataModel {
  final double latitud;
  final double longitud;
  final double velocidad;
  final int nivelSenal;
  final String deviceId;

  GpsDataModel({
    required this.latitud,
    required this.longitud,
    required this.velocidad,
    required this.nivelSenal,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitud': latitud,
      'longitud': longitud,
      'velocidad': velocidad,
      'nivelSenal': nivelSenal,
      'deviceId': deviceId,
    };
  }

  factory GpsDataModel.fromJson(Map<String, dynamic> json) {
    return GpsDataModel(
      latitud: json['latitud']?.toDouble() ?? 0.0,
      longitud: json['longitud']?.toDouble() ?? 0.0,
      velocidad: json['velocidad']?.toDouble() ?? 0.0,
      nivelSenal: json['nivelSenal']?.toInt() ?? 0,
      deviceId: json['deviceId'] ?? '',
    );
  }
}
