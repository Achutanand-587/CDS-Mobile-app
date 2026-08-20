import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../services/secure_db_service.dart';
import '../services/api_sync_service.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: '');
  final _ageCtrl = TextEditingController(text: '');
  final _emergencyCtrl = TextEditingController(text: '+1-800-888-8888');
  final _vehicleCtrl = TextEditingController(text: 'ALPHA_NUMERIC_ID');

  String _selectedBloodGroup = 'O+';
  bool _isDriver = true;
  bool _flagAllergies = false;
  bool _flagCardiac = false;
  bool _flagImplants = false;

  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF191C22);
  static const Color surfaceLowest = Color(0xFF0B0E14);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color secondaryRed = Color(0xFFC5020B);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'
  ];

  void _saveProfile() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full legal name'),
          backgroundColor: secondaryRed,
        ),
      );
      return;
    }

    final secureDb = context.read<SecureDbService>();
    final apiSync = context.read<ApiSyncService>();
    final auth = context.read<AuthService>();

    List<String> allergiesList = [];
    if (_flagAllergies) allergiesList.add('Penicillin, Latex, Venoms');
    List<String> conditionsList = [];
    if (_flagCardiac) conditionsList.add('Arrhythmia, Hypertension');
    List<String> implantsList = [];
    if (_flagImplants) implantsList.add('Pacemaker / ICD Device');

    final profile = Profile(
      profileId: const Uuid().v4(),
      name: name,
      age: int.tryParse(_ageCtrl.text.trim()) ?? 34,
      bloodGroup: _selectedBloodGroup,
      emergencyContact: _emergencyCtrl.text.trim(),
      vehicleRegNumber: _vehicleCtrl.text.trim().toUpperCase(),
      allergies: allergiesList.join(', '),
      conditions: conditionsList.join(', '),
      implantedDevices: implantsList.join(', '),
      isDriver: _isDriver,
      isSelectedForTrip: true,
    );

    await secureDb.saveProfile(profile);
    final userId = auth.currentUser?.uid ?? 'zenith_operator_01';
    final authProvider = auth.currentUser != null ? 'PhoneOTP' : 'ZenithAuth';
    await apiSync.syncProfiles(userId, authProvider);

    if (mounted) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: surfaceLowest,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF272A31),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: primaryCyan.withOpacity(0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.speed, size: 14, color: primaryCyan),
                  SizedBox(width: 6),
                  Text(
                    'TELEM_STAT_v4.2',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryCyan,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Icon(Icons.signal_cellular_alt, size: 18, color: primaryCyan),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Personal Medical & Lifeline Profile Setup',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: onSurface,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Initialize operator parameters. Precision data required for emergency response routing.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),

            // SEC_01 // DEMOGRAPHICS
            _buildSectionHeader('SEC_01 // DEMOGRAPHICS'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel('Full Name'),
                  _buildTextField(_nameCtrl, 'ENTER_LEGAL_NAME'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInputLabel('Age'),
                            _buildTextField(_ageCtrl, '88', isNumber: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInputLabel('Blood Group'),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: surfaceLowest,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: outlineVariant),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  dropdownColor: surface,
                                  isExpanded: true,
                                  value: _selectedBloodGroup,
                                  style: const TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 15,
                                    color: onSurface,
                                  ),
                                  items: _bloodGroups
                                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                      .toList(),
                                  onChanged: (v) => setState(() => _selectedBloodGroup = v!),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInputLabel('Emergency Contact'),
                  _buildTextField(_emergencyCtrl, '+1-800-888-8888'),
                  const SizedBox(height: 12),
                  _buildInputLabel('Vehicle License / ID'),
                  _buildTextField(_vehicleCtrl, 'ALPHA_NUMERIC_ID'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SEC_02 // ROLE_DESIGNATION
            _buildSectionHeader('SEC_02 // ROLE_DESIGNATION'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isDriver = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _isDriver ? primaryCyan : surfaceLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _isDriver ? primaryCyan : outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_car,
                              color: _isDriver ? const Color(0xFF00363A) : onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'DRIVER',
                              style: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: _isDriver ? const Color(0xFF00363A) : onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isDriver = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: !_isDriver ? primaryCyan : surfaceLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: !_isDriver ? primaryCyan : outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.airline_seat_recline_normal,
                              color: !_isDriver ? const Color(0xFF00363A) : onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'PASSENGER',
                              style: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: !_isDriver ? const Color(0xFF00363A) : onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SEC_03 // MEDICAL_FLAGS_CRITICAL
            Row(
              children: [
                _buildSectionHeader('SEC_03 // MEDICAL_FLAGS_CRITICAL'),
                const Spacer(),
                const Icon(Icons.warning_amber_rounded, color: secondaryRed, size: 18),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: outlineVariant),
              ),
              child: Column(
                children: [
                  _buildMedicalCheckbox(
                    title: 'Known Severe Allergies',
                    desc: 'Includes anaphylaxis risks (e.g., penicillin, latex, specific venoms).',
                    value: _flagAllergies,
                    onChanged: (v) => setState(() => _flagAllergies = v!),
                  ),
                  const Divider(color: outlineVariant),
                  _buildMedicalCheckbox(
                    title: 'Chronic Cardiac Conditions',
                    desc: 'Arrhythmia, previous myocardial infarction, or hypertension requiring acute meds.',
                    value: _flagCardiac,
                    onChanged: (v) => setState(() => _flagCardiac = v!),
                  ),
                  const Divider(color: outlineVariant),
                  _buildMedicalCheckbox(
                    title: 'Implanted Medical Devices',
                    desc: 'Pacemakers, ICDs, or neural stimulators susceptible to EM interference.',
                    value: _flagImplants,
                    onChanged: (v) => setState(() => _flagImplants = v!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save Red Button
            ElevatedButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.stars, color: Colors.white),
              label: const Text(
                'SAVE & INITIALIZE LIFELINE',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryRed,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: primaryCyan,
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: onSurfaceVariant,
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: surfaceLowest,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: outlineVariant),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 15,
          color: onSurface,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: onSurfaceVariant, fontSize: 13),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildMedicalCheckbox({
    required String title,
    required String desc,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Material(
      color: Colors.transparent,
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        activeColor: primaryCyan,
        checkColor: const Color(0xFF00363A),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: onSurface,
          ),
        ),
        subtitle: Text(
          desc,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: onSurfaceVariant,
          ),
        ),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}
