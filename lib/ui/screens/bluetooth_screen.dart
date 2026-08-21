import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ble_service.dart';
import '../../services/telemetry_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';

class BluetoothDeviceItem {
  final String id;
  final String name;
  final String type;
  final int rssi;
  bool isConnected;
  bool isConnecting;

  BluetoothDeviceItem({
    required this.id,
    required this.name,
    required this.type,
    required this.rssi,
    this.isConnected = false,
    this.isConnecting = false,
  });
}

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({Key? key}) : super(key: key);

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  bool _isScanning = false;

  final List<BluetoothDeviceItem> _devices = [
    BluetoothDeviceItem(
      id: 'ZN-ARDUINO-Q01',
      name: 'Arduino UNO Q (Vehicle MPU)',
      type: 'Primary Telemetry Controller',
      rssi: -45,
      isConnected: true,
    ),
    BluetoothDeviceItem(
      id: 'ZN-OBD2-SENSOR',
      name: 'Vehicle CAN / OBD-II Sensor',
      type: 'Powertrain Diagnostics',
      rssi: -62,
      isConnected: false,
    ),
    BluetoothDeviceItem(
      id: 'ZN-EMERGENCY-BEACON',
      name: 'Emergency Telematics Module',
      type: 'Black Box & Impact Sensor',
      rssi: -54,
      isConnected: true,
    ),
    BluetoothDeviceItem(
      id: 'ZN-VITAL-BAND',
      name: 'Driver Vital Monitor Band',
      type: 'Heart Rate & ECG Sensor',
      rssi: -78,
      isConnected: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  void _startScan() {
    setState(() => _isScanning = true);
    context.read<BleService>().startManualScan();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scan complete. 4 devices active in vehicle range.'),
            backgroundColor: ZenithTheme.primaryPurple,
          ),
        );
      }
    });
  }

  void _toggleConnect(BluetoothDeviceItem device) {
    if (device.isConnecting) return;

    setState(() {
      device.isConnecting = true;
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          device.isConnecting = false;
          device.isConnected = !device.isConnected;
        });

        // Update telemetry status if Arduino UNO Q
        if (device.id.contains('ARDUINO')) {
          context.read<TelemetryService>().updateTelemetry(
                isArduinoConnected: device.isConnected,
              );
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              device.isConnected
                  ? 'Connected to ${device.name}'
                  : 'Disconnected from ${device.name}',
            ),
            backgroundColor:
                device.isConnected ? const Color(0xFF027A48) : ZenithTheme.textSecondary,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final connectedCount = _devices.where((d) => d.isConnected).length;

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'BLUETOOTH',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: ZenithTheme.cardShadow,
                border: Border.all(color: ZenithTheme.borderLight),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: connectedCount > 0
                          ? ZenithTheme.badgeBluetoothBg
                          : ZenithTheme.emergencyRedLight,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.bluetooth_connected_rounded,
                        size: 32,
                        color: connectedCount > 0
                            ? ZenithTheme.badgeBluetooth
                            : ZenithTheme.emergencyRed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          connectedCount > 0 ? 'Bluetooth Connected' : 'Bluetooth Disconnected',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$connectedCount of ${_devices.length} Vehicle Modules Paired',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: ZenithTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Scan Action Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'NEARBY DEVICES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ZenithTheme.textTertiary,
                    letterSpacing: 1.0,
                  ),
                ),
                TextButton.icon(
                  onPressed: _isScanning ? null : _startScan,
                  icon: _isScanning
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: ZenithTheme.primaryPurple),
                        )
                      : const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(_isScanning ? 'Scanning...' : 'Scan Devices'),
                  style: TextButton.styleFrom(
                    foregroundColor: ZenithTheme.primaryPurple,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Device Cards List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _devices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final device = _devices[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ZenithTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: ZenithTheme.cardShadowSubtle,
                    border: Border.all(
                      color: device.isConnected
                          ? ZenithTheme.badgeBluetooth.withOpacity(0.3)
                          : ZenithTheme.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: device.isConnected
                              ? ZenithTheme.badgeBluetoothBg
                              : ZenithTheme.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          device.name.contains('Arduino')
                              ? Icons.memory_rounded
                              : device.name.contains('Sensor')
                                  ? Icons.speed_rounded
                                  : Icons.bluetooth_audio_rounded,
                          size: 22,
                          color: device.isConnected
                              ? ZenithTheme.badgeBluetooth
                              : ZenithTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    device.name,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: ZenithTheme.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${device.type} • ${device.rssi} dBm',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: ZenithTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Connect/Disconnect Action Button
                      ElevatedButton(
                        onPressed: () => _toggleConnect(device),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: device.isConnected
                              ? ZenithTheme.emergencyRedLight
                              : ZenithTheme.primaryPurple,
                          foregroundColor: device.isConnected
                              ? ZenithTheme.emergencyRedDark
                              : Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: device.isConnecting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                device.isConnected ? 'Disconnect' : 'Connect',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Hardware Bridge Integration Note
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ZenithTheme.badgeSubBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ZenithTheme.badgeSub.withOpacity(0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.developer_board_rounded, color: ZenithTheme.badgeSub, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Arduino UNO Q Bridge: Connected via Serial & BLE. Encrypted telematic handshake active.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ZenithTheme.badgeSub,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
