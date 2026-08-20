import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/ble_service.dart';

class ProximityModal extends StatefulWidget {
  const ProximityModal({Key? key}) : super(key: key);

  @override
  State<ProximityModal> createState() => _ProximityModalState();
}

class _ProximityModalState extends State<ProximityModal> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isConnecting = false;

  static const Color surfaceLowest = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF191C22);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color tertiaryGreen = Color(0xFF72FE88);
  static const Color secondaryRed = Color(0xFFC5020B);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Trigger BLE scanning
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BleService>().startManualScan();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    // Stop scanning when modal is closed
    try {
      context.read<BleService>().stopScan();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bleService = context.watch<BleService>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color: surfaceLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: primaryCyan, width: 2)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Zenith Hardware Dongle BLE Pair',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: onSurfaceVariant),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Central Radar Box
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return ValueListenableBuilder<BluetoothDevice?>(
                  valueListenable: bleService.connectedDevice,
                  builder: (context, connectedDev, _) {
                    final isConnected = connectedDev != null;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Square wave ripple 1
                        if (!isConnected)
                          Container(
                            width: 140 + _pulseController.value * 32,
                            height: 140 + _pulseController.value * 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: primaryCyan.withValues(alpha: 1.0 - _pulseController.value),
                                width: 1.5,
                              ),
                            ),
                          ),
                        // Square wave ripple 2
                        if (!isConnected)
                          Container(
                            width: 140 + ((_pulseController.value + 0.5) % 1.0) * 32,
                            height: 140 + ((_pulseController.value + 0.5) % 1.0) * 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: primaryCyan.withValues(alpha: 1.0 - ((_pulseController.value + 0.5) % 1.0)),
                                width: 1.0,
                              ),
                            ),
                          ),
                        // Central card
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isConnected
                                  ? tertiaryGreen
                                  : primaryCyan.withValues(alpha: 0.5 + _pulseController.value * 0.5),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isConnected ? tertiaryGreen : primaryCyan)
                                    .withValues(alpha: 0.15 + _pulseController.value * 0.2),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isConnected ? Icons.bluetooth_connected : Icons.usb,
                                size: 42,
                                color: isConnected ? tertiaryGreen : primaryCyan,
                              ),
                              const SizedBox(height: 8),
                              ValueListenableBuilder<bool>(
                                valueListenable: bleService.isScanning,
                                builder: (context, scanning, _) {
                                  String label = scanning ? 'SCANNING...' : 'SCAN FINISHED';
                                  if (isConnected) label = 'CONNECTED';
                                  if (_isConnecting) label = 'CONNECTING...';
                                  return Text(
                                    label,
                                    style: TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.5,
                                      color: isConnected ? tertiaryGreen : primaryCyan,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              const Text(
                'DISCOVERED DEVICES',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: onSurfaceVariant,
                ),
              ),
              const Spacer(),
              ValueListenableBuilder<bool>(
                valueListenable: bleService.isScanning,
                builder: (context, scanning, _) {
                  if (scanning) {
                    return const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryCyan,
                      ),
                    );
                  }
                  return GestureDetector(
                    onTap: () => bleService.startManualScan(),
                    child: const Text(
                      'RESCAN',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        color: primaryCyan,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Device Cards List
          Expanded(
            child: StreamBuilder<List<ScanResult>>(
              stream: bleService.scanResults,
              builder: (context, snapshot) {
                final results = snapshot.data ?? [];
                if (results.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hardware dongles found nearby.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final r = results[index];
                    final name = r.device.platformName.isNotEmpty
                        ? r.device.platformName
                        : 'UNKNOWN_DEVICE';
                    final isConnected = bleService.connectedDevice.value?.remoteId == r.device.remoteId;
                    return _buildDeviceCard(
                      device: r.device,
                      name: name,
                      address: r.device.remoteId.str,
                      rssi: r.rssi,
                      isConnected: isConnected,
                      onTap: () async {
                        if (isConnected) {
                          await bleService.disconnectDevice();
                        } else {
                          setState(() => _isConnecting = true);
                          final ok = await bleService.connectToDevice(r.device);
                          setState(() => _isConnecting = false);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok ? 'Successfully paired with $name' : 'Connection failed to $name',
                                  style: const TextStyle(fontFamily: 'JetBrains Mono'),
                                ),
                                backgroundColor: ok ? tertiaryGreen : secondaryRed,
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Manual Entry Button
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: primaryCyan),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'MANUAL ENTRY',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: primaryCyan,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard({
    required BluetoothDevice device,
    required String name,
    required String address,
    required int rssi,
    required bool isConnected,
    required VoidCallback onTap,
  }) {
    final rssiSignalGood = rssi > -70;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isConnected ? tertiaryGreen : outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isConnected ? Icons.bluetooth_connected : Icons.bluetooth,
              color: isConnected ? tertiaryGreen : primaryCyan,
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$rssi dBm',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Icon(
                  rssiSignalGood ? Icons.network_cell : Icons.signal_cellular_alt_1_bar,
                  color: isConnected
                      ? tertiaryGreen
                      : (rssiSignalGood ? tertiaryGreen : secondaryRed),
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
