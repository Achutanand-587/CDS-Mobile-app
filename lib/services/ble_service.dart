import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_sync_service.dart';
import 'secure_db_service.dart';

class BleService {
  final ApiSyncService _apiSyncService;
  final SecureDbService _dbService;

  static const String _serviceUuid = '4FA10001-C4C7-4C5E-B5E3-7B9C189674D7';
  static const String _characteristicUuid = '4FA10002-C4C7-4C5E-B5E3-7B9C189674D7';

  // Shared pre-negotiated key for AES-256-GCM
  final encrypt.Key _key = encrypt.Key.fromUtf8('32characterslongsecretkey1234567');

  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<bool>? _scanningStateSub;

  final ValueNotifier<bool> isScanning = ValueNotifier<bool>(false);
  final ValueNotifier<BluetoothDevice?> connectedDevice = ValueNotifier<BluetoothDevice?>(null);

  /// True only on mobile platforms (Android/iOS) where flutter_blue_plus native code is safe to call without C++ WinRT runtime aborts.
  static bool get _isMobilePlatform {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  BleService(this._apiSyncService, this._dbService) {
    debugPrint('BleService created (mobile BLE active: $_isMobilePlatform)');

    if (_isMobilePlatform) {
      try {
        _scanningStateSub = FlutterBluePlus.isScanning.listen(
          (scanning) => isScanning.value = scanning,
          onError: (e) => debugPrint('BLE scanning state error: $e'),
        );
      } catch (e) {
        debugPrint('BLE initialization error: $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Scanning
  // ---------------------------------------------------------------------------

  Future<void> startBackgroundScan() async {
    if (!_isMobilePlatform) return;

    _scanSub?.cancel();

    final prefs = await SharedPreferences.getInstance();
    final lastDeviceId = prefs.getString('last_ble_device_id');

    try {
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
      );
    } catch (e) {
      debugPrint('Start scan error: $e');
      return;
    }

    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        if (lastDeviceId != null && r.device.remoteId.str == lastDeviceId) {
          _handleDeviceDiscovered(r.device);
          break;
        } else if (lastDeviceId == null) {
          _handleDeviceDiscovered(r.device);
        }
      }
    }, onError: (e) => debugPrint('Scan results error: $e'));
  }

  Future<void> startManualScan() async {
    if (!_isMobilePlatform) return;

    await _scanSub?.cancel();
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Start manual scan error: $e');
    }
  }

  Future<void> stopScan() async {
    if (!_isMobilePlatform) return;
    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      debugPrint('Stop scan error: $e');
    }
  }

  Stream<List<ScanResult>> get scanResults {
    if (!_isMobilePlatform) return const Stream.empty();
    return FlutterBluePlus.scanResults;
  }

  // ---------------------------------------------------------------------------
  // Connection
  // ---------------------------------------------------------------------------

  Future<bool> connectToDevice(BluetoothDevice device) async {
    if (!_isMobilePlatform) return false;
    await stopScan();
    try {
      await device.connect(
        timeout: const Duration(seconds: 8),
        license: License.nonprofit,
      );
      connectedDevice.value = device;

      final services = await device.discoverServices();
      bool targetFound = false;
      for (final service in services) {
        if (service.uuid.toString().toUpperCase() == _serviceUuid) {
          for (final c in service.characteristics) {
            if (c.uuid.toString().toUpperCase() == _characteristicUuid) {
              await _syncDataToTerminal(c);
              targetFound = true;
            }
          }
        }
      }

      if (targetFound) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('last_ble_device_id', device.remoteId.str);
      }
      return true;
    } catch (e) {
      debugPrint('BLE Connection error: $e');
      connectedDevice.value = null;
      return false;
    }
  }

  Future<void> disconnectDevice() async {
    if (!_isMobilePlatform) return;
    final dev = connectedDevice.value;
    if (dev != null) {
      try {
        await dev.disconnect();
      } catch (e) {
        debugPrint('BLE Disconnect error: $e');
      }
      connectedDevice.value = null;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _handleDeviceDiscovered(BluetoothDevice device) async {
    await stopScan();
    await connectToDevice(device);
  }

  Future<void> _syncDataToTerminal(BluetoothCharacteristic c) async {
    try {
      final profiles = await _dbService.getProfiles();
      final selected = profiles.where((p) => p.isSelectedForTrip).toList();
      if (selected.isEmpty) return;

      final profile = selected.first;
      final rawData = '\$DATA|${profile.name}|${profile.age}|${profile.bloodGroup}#';

      final iv = encrypt.IV.fromLength(12);
      final encrypter = encrypt.Encrypter(
        encrypt.AES(_key, mode: encrypt.AESMode.gcm),
      );
      final encrypted = encrypter.encrypt(rawData, iv: iv);

      await c.write(iv.bytes + encrypted.bytes, withoutResponse: false);
      debugPrint('Encrypted data synced to hardware terminal.');
    } catch (e) {
      debugPrint('BLE data sync error: $e');
    }
  }

  Future<void> triggerSosEmergency() async {
    debugPrint('🚨 BleService: Transmitting emergency SOS trigger packet...');
    if (!_isMobilePlatform || connectedDevice.value == null) return;
    // Broadcast emergency encrypted flag
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void dispose() {
    _scanSub?.cancel();
    _scanningStateSub?.cancel();
    isScanning.dispose();
    connectedDevice.dispose();
  }
}
