import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/secure_db_service.dart';
import '../services/ble_service.dart';
import '../models/user_profile.dart';
import 'onboarding_screen.dart';
import 'proximity_modal.dart';
import 'passenger_bank_modal.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentSpeed = 68;
  bool _isSosActive = false;

  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF191C22);
  static const Color surfaceLowest = Color(0xFF0B0E14);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color secondaryRed = Color(0xFFC5020B);
  static const Color errorRed = Color(0xFFFFB4AA);
  static const Color tertiaryGreen = Color(0xFF72FE88);
  static const Color tertiaryContainerGreen = Color(0xFF006E28);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  final List<Profile> _manifest = [
    Profile(
      profileId: 'OP-772A',
      name: 'Sophia Vance',
      age: 34,
      weightKg: 62,
      bloodGroup: 'O+',
      emergencyContact: '+1 (555) 911-0199',
      allergies: 'Penicillin',
      isSelectedForTrip: true,
    ),
    Profile(
      profileId: 'OP-772B',
      name: 'Leo Vance',
      age: 12,
      weightKg: 45,
      bloodGroup: 'A-',
      emergencyContact: '+1 (555) 911-0199',
      isSelectedForTrip: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: surfaceLowest,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.speed, color: primaryCyan, size: 20),
            const SizedBox(width: 8),
            const Text(
              'TELEM_STAT_v4.2',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: primaryCyan,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: tertiaryContainerGreen,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'DONGLE SYNCED',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: tertiaryGreen,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAlignment: CrossAlignment.stretch,
          children: [
            // Telematics Overview Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: primaryCyan.withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(
                    color: primaryCyan.withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricWidget('SPEED', '$_currentSpeed km/h', Icons.speed),
                  _buildMetricWidget('G-FORCE', '1.02 G', Icons.sensors),
                  _buildMetricWidget('NETWORK', '4G LTE', Icons.wifi),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // SOS Central Trigger Button
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() => _isSosActive = !_isSosActive);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _isSosActive ? '🚨 EMERGENCY SOS ACTIVATED! INGESTING TELEMETRY...' : 'SOS CANCELED',
                        style: const TextStyle(fontFamily: 'JetBrains Mono'),
                      ),
                      backgroundColor: _isSosActive ? secondaryRed : primaryCyan,
                    ),
                  );
                },
                child: Container(
                  width: 175,
                  height: 175,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isSosActive ? secondaryRed : const Color(0xFF272A31),
                    border: Border.all(
                      color: _isSosActive ? errorRed : primaryCyan,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSosActive ? secondaryRed : primaryCyan).withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 48,
                        color: _isSosActive ? Colors.white : primaryCyan,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isSosActive ? 'SOS ACTIVE' : 'HOLD SOS',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _isSosActive ? Colors.white : primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Quick Modals Navigation Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPassengerModal(context),
                    icon: const Icon(Icons.people_outline, color: primaryCyan),
                    label: const Text(
                      'PASSENGER BANK',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primaryCyan,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primaryCyan),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openHardwareModal(context),
                    icon: const Icon(Icons.bluetooth_searching, color: primaryCyan),
                    label: const Text(
                      'BLE PAIRING',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primaryCyan,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primaryCyan),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricWidget(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: primaryCyan, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: onSurface,
          ),
        ),
      ],
    );
  }

  void _openPassengerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PassengerBankModal(
        manifest: _manifest,
        onManifestUpdated: (newManifest) {
          setState(() {
            _manifest.clear();
            _manifest.addAll(newManifest);
          });
        },
      ),
    );
  }

  void _openHardwareModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProximityModal(),
    );
  }
}
