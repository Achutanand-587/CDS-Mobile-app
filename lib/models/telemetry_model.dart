class VehicleTelemetry {
  final int speed; // in km/h
  final double gForce; // in G
  final String network; // e.g. "4G LTE", "5G", "No Signal"
  final DateTime timestamp;
  final bool isArduinoConnected;
  final double batteryVoltage;
  final double cabinTemperature;
  final bool crashDetected;

  const VehicleTelemetry({
    required this.speed,
    required this.gForce,
    required this.network,
    required this.timestamp,
    this.isArduinoConnected = true,
    this.batteryVoltage = 12.6,
    this.cabinTemperature = 22.5,
    this.crashDetected = false,
  });

  factory VehicleTelemetry.initial() {
    return VehicleTelemetry(
      speed: 68,
      gForce: 1.02,
      network: '4G LTE',
      timestamp: DateTime.now(),
      isArduinoConnected: true,
    );
  }

  factory VehicleTelemetry.fromJson(Map<String, dynamic> json) {
    return VehicleTelemetry(
      speed: (json['speed'] as num?)?.toInt() ?? 0,
      gForce: (json['gForce'] as num?)?.toDouble() ?? 1.0,
      network: json['network'] as String? ?? '4G LTE',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      isArduinoConnected: json['isArduinoConnected'] as bool? ?? false,
      batteryVoltage: (json['batteryVoltage'] as num?)?.toDouble() ?? 12.6,
      cabinTemperature: (json['cabinTemperature'] as num?)?.toDouble() ?? 22.0,
      crashDetected: json['crashDetected'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'speed': speed,
        'gForce': gForce,
        'network': network,
        'timestamp': timestamp.toIso8601String(),
        'isArduinoConnected': isArduinoConnected,
        'batteryVoltage': batteryVoltage,
        'cabinTemperature': cabinTemperature,
        'crashDetected': crashDetected,
      };

  VehicleTelemetry copyWith({
    int? speed,
    double? gForce,
    String? network,
    DateTime? timestamp,
    bool? isArduinoConnected,
    double? batteryVoltage,
    double? cabinTemperature,
    bool? crashDetected,
  }) {
    return VehicleTelemetry(
      speed: speed ?? this.speed,
      gForce: gForce ?? this.gForce,
      network: network ?? this.network,
      timestamp: timestamp ?? this.timestamp,
      isArduinoConnected: isArduinoConnected ?? this.isArduinoConnected,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      cabinTemperature: cabinTemperature ?? this.cabinTemperature,
      crashDetected: crashDetected ?? this.crashDetected,
    );
  }
}
