import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'api_sync_service.dart';
import 'secure_db_service.dart';

class BleService {
  final ApiSyncService _apiSyncService;
  final SecureDbService _dbService;

  static const String SERVICE_UUID = "4FA10001-C4C7-4C5E-B5E3-7B9C189674D7";
  static const String CHARACTERISTIC_UUID = "4FA10002-C4C7-4C5E-B5E3-7B9C189674D7";
  
  // Shared pre-negotiated key for AES-256-GCM
  final encrypt.Key _key = encrypt.Key.fromUtf8('32characterslongsecretkey1234567');

  BleService(this._apiSyncService, this._dbService);

  void startBackgroundScan() {
    FlutterBluePlus.startScan(
      withServices: [Guid(SERVICE_UUID)],
      timeout: const Duration(seconds: 15),
    );

    FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult r in results) {
        // Crash Detection Gateway detected!
        _handleDeviceDiscovered(r.device);
      }
    });
  }

  Future<void> _handleDeviceDiscovered(BluetoothDevice device) async {
    await FlutterBluePlus.stopScan();
    try {
      await device.connect(license: License.nonprofit);
      List<BluetoothService> services = await device.discoverServices();
      for (BluetoothService service in services) {
        if (service.uuid.toString().toUpperCase() == SERVICE_UUID.toUpperCase()) {
          for (BluetoothCharacteristic c in service.characteristics) {
            if (c.uuid.toString().toUpperCase() == CHARACTERISTIC_UUID.toUpperCase()) {
              await _syncDataToTerminal(c);
            }
          }
        }
      }
    } catch (e) {
      print('BLE Connection error: $e');
    }
  }

  Future<void> _syncDataToTerminal(BluetoothCharacteristic c) async {
    // Generate AES-256-GCM encrypted payload
    final profiles = await _dbService.getProfiles();
    if (profiles.isEmpty) return;

    // Example payload: $DATA|Name|Age|...#
    final profile = profiles.first; 
    final rawData = "\$DATA|${profile.name}|${profile.age}|${profile.bloodGroup}#";
    
    final iv = encrypt.IV.fromLength(12); // GCM standard IV length
    final encrypter = encrypt.Encrypter(encrypt.AES(_key, mode: encrypt.AESMode.gcm));
    final encrypted = encrypter.encrypt(rawData, iv: iv);

    // Write encrypted data to terminal
    final payloadBytes = iv.bytes + encrypted.bytes;
    await c.write(payloadBytes, withoutResponse: false);
    print("Encrypted data synced to hardware terminal.");
  }
}
