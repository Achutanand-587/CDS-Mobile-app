import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/user_profile.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({Key? key}) : super(key: key);

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _emergencyContactCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController(text: 'ZN-CAR-2026');
  final _allergiesCtrl = TextEditingController();
  final _conditionsCtrl = TextEditingController();
  final _implantsCtrl = TextEditingController();

  String _selectedBloodGroup = 'O+';
  bool _isDriver = false;
  bool _addToActiveTrip = true;
  bool _isSaving = false;

  final List<String> _bloodGroups = [
    'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _emergencyContactCtrl.dispose();
    _vehicleCtrl.dispose();
    _allergiesCtrl.dispose();
    _conditionsCtrl.dispose();
    _implantsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final newMember = Profile(
        profileId: 'ZN-${const Uuid().v4().substring(0, 5).toUpperCase()}',
        name: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
        weightKg: int.tryParse(_weightCtrl.text.trim()) ?? 70,
        bloodGroup: _selectedBloodGroup,
        emergencyContact: _emergencyContactCtrl.text.trim(),
        vehicleRegNumber: _vehicleCtrl.text.trim(),
        allergies: _allergiesCtrl.text.trim().isEmpty ? 'None' : _allergiesCtrl.text.trim(),
        conditions: _conditionsCtrl.text.trim().isEmpty ? 'None' : _conditionsCtrl.text.trim(),
        implantedDevices: _implantsCtrl.text.trim().isEmpty ? 'None' : _implantsCtrl.text.trim(),
        isDriver: _isDriver,
        isSelectedForTrip: _addToActiveTrip,
      );

      await context.read<MemberService>().addMember(newMember);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${newMember.name} successfully registered to vehicle lifeline!'),
            backgroundColor: const Color(0xFF027A48),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save member: $e'),
            backgroundColor: ZenithTheme.emergencyRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'ADD MEMBER',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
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
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: ZenithTheme.badgeAddBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 30,
                          color: ZenithTheme.badgeAdd,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Register Vehicle Occupant',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: ZenithTheme.textPrimary,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Clinical records will sync with telemetry during emergencies.',
                            style: TextStyle(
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

              // Section 1: Personal Details
              _buildSectionTitle('1. PERSONAL DETAILS'),
              const SizedBox(height: 10),

              _buildTextField(
                controller: _nameCtrl,
                label: 'Full Legal Name',
                hint: 'e.g. Eleanor Vance',
                icon: Icons.person_outline_rounded,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Please enter member name' : null,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _ageCtrl,
                      label: 'Age',
                      hint: 'e.g. 28',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _weightCtrl,
                      label: 'Weight (kg)',
                      hint: 'e.g. 68',
                      icon: Icons.fitness_center_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section 2: Emergency Contact & Vehicle Info
              _buildSectionTitle('2. EMERGENCY CONTACT & VEHICLE'),
              const SizedBox(height: 10),

              _buildTextField(
                controller: _emergencyContactCtrl,
                label: 'Emergency ICE Phone Number',
                hint: '+1 (555) 019-2834',
                icon: Icons.phone_in_talk_outlined,
                keyboardType: TextInputType.phone,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Please enter emergency contact' : null,
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _vehicleCtrl,
                label: 'Vehicle Assigned',
                hint: 'ZN-CAR-2026',
                icon: Icons.directions_car_outlined,
              ),

              const SizedBox(height: 24),

              // Section 3: Clinical & Medical Profile
              _buildSectionTitle('3. MEDICAL & CLINICAL PROFILE'),
              const SizedBox(height: 10),

              // Blood Group Selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.bloodtype_outlined, size: 18, color: ZenithTheme.emergencyRed),
                        SizedBox(width: 8),
                        Text(
                          'Blood Group',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                      ],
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
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : ZenithTheme.textPrimary,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? ZenithTheme.emergencyRed
                                : ZenithTheme.borderLight,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _allergiesCtrl,
                label: 'Allergies (Drugs, Foods, Venoms)',
                hint: 'e.g. Penicillin, Latex, Peanuts (or None)',
                icon: Icons.warning_amber_rounded,
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _conditionsCtrl,
                label: 'Chronic Medical Conditions',
                hint: 'e.g. Asthma, Hypertension, Diabetes (or None)',
                icon: Icons.healing_outlined,
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _implantsCtrl,
                label: 'Implanted Devices / Medications',
                hint: 'e.g. Pacemaker, Insulin Pump, Beta Blockers (or None)',
                icon: Icons.medical_services_outlined,
              ),

              const SizedBox(height: 20),

              // Trip Options
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _addToActiveTrip,
                      activeColor: ZenithTheme.primaryPurple,
                      onChanged: (val) => setState(() => _addToActiveTrip = val),
                      title: const Text(
                        'Add to Active Trip Immediately',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Occupant is currently seated inside vehicle',
                        style: TextStyle(fontSize: 12, color: ZenithTheme.textSecondary),
                      ),
                    ),
                    const Divider(height: 1, color: ZenithTheme.borderLight),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isDriver,
                      activeColor: ZenithTheme.primaryPurple,
                      onChanged: (val) => setState(() => _isDriver = val),
                      title: const Text(
                        'Assign as Primary Driver',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Designates operator of vehicle telematic system',
                        style: TextStyle(fontSize: 12, color: ZenithTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Action Buttons: Cancel / Submit
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ZenithTheme.textSecondary,
                        side: const BorderSide(color: ZenithTheme.borderLight),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _submitForm,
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
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_alt_1_rounded, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Add Member',
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        color: ZenithTheme.textTertiary,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: ZenithTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ZenithTheme.borderLight),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ZenithTheme.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: ZenithTheme.textSecondary, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: const TextStyle(fontSize: 13, color: ZenithTheme.textSecondary),
          hintStyle: const TextStyle(fontSize: 13, color: ZenithTheme.textTertiary),
        ),
      ),
    );
  }
}
