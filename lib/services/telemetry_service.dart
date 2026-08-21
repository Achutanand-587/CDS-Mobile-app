import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/telemetry_model.dart';

class TelemetryService extends ChangeNotifier {
  VehicleTelemetry _currentTelemetry = VehicleTelemetry.initial();
  Timer? _simulationTimer;
  bool _simulationEnabled = true;
  final Random _random = Random();

  VehicleTelemetry get telemetry => _currentTelemetry;
  int get speed => _currentTelemetry.speed;
  double get gForce => _currentTelemetry.gForce;
  String get network => _currentTelemetry.network;
  bool get isArduinoConnected => _currentTelemetry.isArduinoConnected;
  bool get simulationEnabled => _simulationEnabled;

  TelemetryService({bool startSimulation = true}) {
    _simulationEnabled = startSimulation;
    if (_simulationEnabled) {
      _startTelemetrySimulation();
    }
  }

  void _startTelemetrySimulation() {
    _simulationTimer?.cancel();
    if (!_simulationEnabled) return;

    _simulationTimer = Timer.periodic(const Duration(milliseconds: 2500), (timer) {
      if (!_simulationEnabled) return;

      // Realistic subtle variance around 68 km/h and 1.02 G
      final speedDelta = _random.nextInt(5) - 2; // -2 to +2
      final gForceDelta = (_random.nextDouble() * 0.06) - 0.03; // -0.03 to +0.03

      final newSpeed = (_currentTelemetry.speed + speedDelta).clamp(58, 82);
      final newGForce = double.parse(
        (_currentTelemetry.gForce + gForceDelta).clamp(0.96, 1.15).toStringAsFixed(2),
      );

      _currentTelemetry = _currentTelemetry.copyWith(
        speed: newSpeed,
        gForce: newGForce,
        timestamp: DateTime.now(),
      );
      notifyListeners();
    });
  }

  /// Direct hardware ingestion hook for Arduino UNO Q / Qualcomm bridge
  void ingestArduinoTelemetry(Map<String, dynamic> rawData) {
    _simulationEnabled = false;
    _simulationTimer?.cancel();

    _currentTelemetry = VehicleTelemetry.fromJson(rawData);
    notifyListeners();
  }

  /// Update telemetry manually (e.g. from tests or debug controls)
  void updateTelemetry({
    int? speed,
    double? gForce,
    String? network,
    bool? isArduinoConnected,
  }) {
    _currentTelemetry = _currentTelemetry.copyWith(
      speed: speed,
      gForce: gForce,
      network: network,
      isArduinoConnected: isArduinoConnected,
      timestamp: DateTime.now(),
    );
    notifyListeners();
  }

  void toggleSimulation(bool enabled) {
    _simulationEnabled = enabled;
    if (_simulationEnabled) {
      _startTelemetrySimulation();
    } else {
      _simulationTimer?.cancel();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
