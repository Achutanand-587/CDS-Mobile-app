import 'dart:async';
import 'package:flutter/foundation.dart';
import 'ble_service.dart';
import 'telemetry_service.dart';

enum SosState {
  inactive,
  activating,
  active,
  resolving,
}

class SosService extends ChangeNotifier {
  final BleService? _bleService;
  final TelemetryService? _telemetryService;

  SosState _state = SosState.inactive;
  DateTime? _activatedAt;
  double _activationProgress = 0.0;
  Timer? _activationTimer;
  int _sosIncidentId = 0;

  SosState get state => _state;
  bool get isSosActive => _state == SosState.active;
  bool get isActivating => _state == SosState.activating;
  double get activationProgress => _activationProgress;
  DateTime? get activatedAt => _activatedAt;
  int get sosIncidentId => _sosIncidentId;

  SosService({BleService? bleService, TelemetryService? telemetryService})
      : _bleService = bleService,
        _telemetryService = telemetryService;

  void startHoldActivation({VoidCallback? onComplete}) {
    if (_state == SosState.active) return;

    _state = SosState.activating;
    _activationProgress = 0.0;
    notifyListeners();

    _activationTimer?.cancel();
    const tickIntervalMs = 50;
    const totalDurationMs = 1200; // 1.2s hold requirement
    const step = tickIntervalMs / totalDurationMs;

    _activationTimer = Timer.periodic(const Duration(milliseconds: tickIntervalMs), (timer) {
      _activationProgress += step;
      if (_activationProgress >= 1.0) {
        _activationProgress = 1.0;
        timer.cancel();
        triggerSos();
        onComplete?.call();
      }
      notifyListeners();
    });
  }

  void cancelHoldActivation() {
    if (_state == SosState.activating) {
      _activationTimer?.cancel();
      _activationProgress = 0.0;
      _state = SosState.inactive;
      notifyListeners();
    }
  }

  void triggerSos() {
    _activationTimer?.cancel();
    _activationProgress = 1.0;
    _state = SosState.active;
    _activatedAt = DateTime.now();
    _sosIncidentId++;

    debugPrint('🚨 [SOS EMERGENCY TRIGGERED] Incident ID: ZEN-$_sosIncidentId');

    // Transmit emergency telemetry packet if BLE is connected
    try {
      _bleService?.triggerSosEmergency();
    } catch (e) {
      debugPrint('BLE SOS trigger error: $e');
    }

    notifyListeners();
  }

  void resolveSos() {
    _state = SosState.resolving;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 600), () {
      _state = SosState.inactive;
      _activationProgress = 0.0;
      _activatedAt = null;
      notifyListeners();
      debugPrint('✅ [SOS EMERGENCY RESOLVED]');
    });
  }

  @override
  void dispose() {
    _activationTimer?.cancel();
    super.dispose();
  }
}
