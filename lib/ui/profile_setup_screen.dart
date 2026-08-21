import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../services/secure_db_service.dart';
import '../services/api_sync_service.dart';
import '../services/auth_service.dart';
import '../services/member_service.dart';
import 'theme/zenith_theme.dart';
import 'dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: '');
  final _ageCtrl = TextEditingController(text: '28');
  final _weightCtrl = TextEditingController(text: '72');
  final _emergencyCtrl = TextEditingController(text: '+1 (555) 911-0199');
  final _vehicleCtrl = TextEditingController(text: 'ZN-CAR-2026');

  String _selectedBloodGroup = 'O+';
  bool _isDriver = true;
  bool _flagAllergies = false;
  bool _flagCardiac = false;
  bool _flagImplants = false;
  bool _isSaving = false;

  final List<String> _bloodGroups = [
    'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _emergencyCtrl.dispose();
    _vehicleCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full legal name'),
          backgroundColor: ZenithTheme.emergencyRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final secureDb = context.read<SecureDbService>();
    final apiSync = context.read<ApiSyncService>();
    final auth = context.read<AuthService>();
    final memberService = context.read<MemberService>();

    List<String> allergiesList = [];
    if (_flagAllergies) allergiesList.add('Penicillin, Latex');
    List<String> conditionsList = [];
    if (_flagCardiac) conditionsList.add('Cardiovascular / Arrhythmia');
    List<String> implantsList = [];
    if (_flagImplants) implantsList.add('Pacemaker / Insulin Pump');

    final profile = Profile(
      profileId: 'ZN-${const Uuid().v4().substring(0, 5).toUpperCase()}',
      name: name,
      age: int.tryParse(_ageCtrl.text.trim()) ?? 28,
      weightKg: int.tryParse(_weightCtrl.text.trim()) ?? 72,
      bloodGroup: _selectedBloodGroup,
      emergencyContact: _emergencyCtrl.text.trim(),
      vehicleRegNumber: _vehicleCtrl.text.trim(),
      allergies: allergiesList.join(', '),
      conditions: conditionsList.join(', '),
      implantedDevices: implantsList.join(', '),
      isDriver: _isDriver,
      isSelectedForTrip: true,
    );

    try {
      await secureDb.saveProfile(profile);
      await apiSync.syncProfileToCloud(profile);
      await auth.setPermanentlyLoggedIn(true);
      await memberService.loadMembers();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: ZenithTheme.emergencyRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: ZenithTheme.primaryPurple,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: ZenithTheme.sosGlowPurple,
                      ),
                      child: const Icon(Icons.person_pin_rounded, color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Driver Profile Setup',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ZenithTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Configure your vehicle emergency responder card',
                      style: TextStyle(fontSize: 12.5, color: ZenithTheme.textSecondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Form Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: ZenithTheme.cardShadow,
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(
                      controller: _nameCtrl,
                      label: 'Full Legal Name',
                      hint: 'e.g. Achutanand',
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _ageCtrl,
                            label: 'Age',
                            hint: '28',
                            icon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _weightCtrl,
                            label: 'Weight (kg)',
                            hint: '72',
                            icon: Icons.fitness_center_outlined,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _emergencyCtrl,
                      label: 'Emergency ICE Contact',
                      hint: '+1 (555) 911-0199',
                      icon: Icons.phone_in_talk_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _vehicleCtrl,
                      label: 'Vehicle Assigned',
                      hint: 'ZN-CAR-2026',
                      icon: Icons.directions_car_outlined,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Blood Group & Flags
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: ZenithTheme.cardShadow,
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CLINICAL EMERGENCY FLAGS',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: ZenithTheme.textTertiary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _bloodGroups.map((bg) {
                        final isSelected = _selectedBloodGroup == bg;
                        return ChoiceChip(
                          label: Text(bg),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedBloodGroup = bg);
                          },
                          selectedColor: ZenithTheme.emergencyRed,
                          backgroundColor: ZenithTheme.background,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : ZenithTheme.textPrimary,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? ZenithTheme.emergencyRed
                                : ZenithTheme.borderLight,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _flagAllergies,
                      activeColor: ZenithTheme.emergencyRed,
                      title: const Text(
                        'Severe Medical Allergies (Penicillin / Latex)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (val) => setState(() => _flagAllergies = val ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _flagCardiac,
                      activeColor: ZenithTheme.emergencyRed,
                      title: const Text(
                        'Cardiac / High Blood Pressure History',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (val) => setState(() => _flagCardiac = val ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _flagImplants,
                      activeColor: ZenithTheme.emergencyRed,
                      title: const Text(
                        'Implanted Devices (Pacemaker / Stent)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (val) => setState(() => _flagImplants = val ?? false),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ZenithTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Complete Setup & Launch Dashboard',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: ZenithTheme.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZenithTheme.borderLight),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ZenithTheme.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: ZenithTheme.textSecondary, size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          labelStyle: const TextStyle(fontSize: 12.5, color: ZenithTheme.textSecondary),
          hintStyle: const TextStyle(fontSize: 12.5, color: ZenithTheme.textTertiary),
        ),
      ),
    );
  }
}
