import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../services/secure_db_service.dart';
import 'profile_setup_screen.dart';

class PassengerBankModal extends StatefulWidget {
  final List<Profile> manifest;
  final Function(List<Profile>)? onManifestUpdated;

  const PassengerBankModal({
    Key? key,
    required this.manifest,
    this.onManifestUpdated,
  }) : super(key: key);

  @override
  State<PassengerBankModal> createState() => _PassengerBankModalState();
}

class _PassengerBankModalState extends State<PassengerBankModal> {
  late List<Profile> _profiles;
  bool _isLoading = false;

  static const Color surfaceLowest = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF191C22);
  static const Color surfaceContainerHigh = Color(0xFF272A31);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color secondaryRed = Color(0xFFC5020B);
  static const Color errorContainerRed = Color(0xFF93000A);
  static const Color errorRed = Color(0xFFFFB4AA);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  @override
  void initState() {
    super.initState();
    _profiles = List.from(widget.manifest);
    if (_profiles.isEmpty) {
      _loadProfilesFromDb();
    }
  }

  Future<void> _loadProfilesFromDb() async {
    setState(() => _isLoading = true);
    final secureDb = context.read<SecureDbService>();
    final dbProfiles = await secureDb.getProfiles();
    setState(() {
      _profiles = dbProfiles;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.84,
      decoration: const BoxDecoration(
        color: surfaceLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: primaryCyan, width: 2)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Row(
            children: [
              const Icon(Icons.people_outline, color: primaryCyan, size: 18),
              const SizedBox(width: 6),
              const Text(
                'TELEM_STAT_v4.2',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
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
          const SizedBox(height: 4),

          const Text(
            'Passenger Manifest Selector',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: onSurface,
            ),
          ),
          const Text(
            'SELECT OCCUPANTS FOR TRIP SYNCHRONIZATION',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),

          // + ADD NEW Button
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
                );
                _loadProfilesFromDb();
              },
              icon: const Icon(Icons.add, size: 16, color: primaryCyan),
              label: const Text(
                '+ ADD NEW',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryCyan),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Passenger Cards
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: primaryCyan))
                : ListView.separated(
                    itemCount: _profiles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final p = _profiles[idx];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: p.isSelectedForTrip ? primaryCyan : outlineVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: p.isSelectedForTrip,
                                  activeColor: primaryCyan,
                                  checkColor: const Color(0xFF00363A),
                                  onChanged: (val) {
                                    setState(() => p.isSelectedForTrip = val ?? false);
                                  },
                                ),
                                Text(
                                  'ID: ${p.profileId}',
                                  style: const TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: surfaceContainerHigh,
                                    border: Border.all(color: outlineVariant),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    'BLOOD ${p.bloodGroup}',
                                    style: const TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 44.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'AGE: ${p.age}',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      Text(
                                        'WEIGHT_KG: ${p.weightKg}',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (p.allergies.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: errorContainerRed,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                      child: Text(
                                        'ALLERGY: ${p.allergies.toUpperCase()}',
                                        style: const TextStyle(
                                          fontFamily: 'JetBrains Mono',
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: errorRed,
                                        ),
                                      ),
                                    )
                                  else
                                    const Text(
                                      'NO_MEDICAL_FLAGS',
                                      style: TextStyle(
                                        fontFamily: 'JetBrains Mono',
                                        fontSize: 11,
                                        color: onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),

          // Confirm Red Button
          ElevatedButton.icon(
            onPressed: () {
              if (widget.onManifestUpdated != null) {
                widget.onManifestUpdated!(_profiles);
              }
              Navigator.pop(context);
            },
            icon: const Icon(Icons.sync, color: Colors.white),
            label: const Text(
              'CONFIRM TRIP MANIFEST & SYNC',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryRed,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ],
      ),
    );
  }
}
