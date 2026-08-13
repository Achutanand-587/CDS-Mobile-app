import 'package:flutter/material.dart';

class ProximityModal extends StatefulWidget {
  const ProximityModal({Key? key}) : super(key: key);

  @override
  State<ProximityModal> createState() => _ProximityModalState();
}

class _ProximityModalState extends State<ProximityModal> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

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
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color: surfaceLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: primaryCyan, width: 2)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAlignment: CrossAlignment.stretch,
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
                return Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: primaryCyan.withOpacity(0.5 + _pulseController.value * 0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryCyan.withOpacity(0.15 + _pulseController.value * 0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.usb, size: 42, color: primaryCyan),
                      SizedBox(height: 8),
                      Text(
                        'SCANNING...',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: primaryCyan,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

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
          const SizedBox(height: 10),

          // Device Cards List
          Expanded(
            child: ListView(
              children: [
                _buildDeviceCard(
                  name: 'ZENITH-DONGLE-9482',
                  hwRev: 'HW_REV_2.1',
                  rssi: '-58 dBm',
                  isGood: true,
                ),
                const SizedBox(height: 10),
                _buildDeviceCard(
                  name: 'ZENITH-DONGLE-1184',
                  hwRev: 'HW_REV_1.0',
                  rssi: '-89 dBm',
                  isGood: false,
                ),
              ],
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
    required String name,
    required String hwRev,
    required String rssi,
    required bool isGood,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: outlineVariant),
      ),
      child: Row(
        children: [
          const Icon(Icons.bluetooth, color: primaryCyan, size: 22),
          const SizedBox(width: 14),
          Column(
            crossAlignment: CrossAlignment.start,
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
                hwRev,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            alignment: CrossAlignment.end,
            children: [
              Text(
                rssi,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Icon(
                isGood ? Icons.network_cell : Icons.signal_cellular_alt_1_bar,
                color: isGood ? tertiaryGreen : secondaryRed,
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
