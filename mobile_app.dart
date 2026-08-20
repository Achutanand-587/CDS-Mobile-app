import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// PROJECT ZENITH — CONSOLIDATED MOBILE APPLICATION (mobile_app.dart)
// Futuristic Telematic Dark Mode Design System & Full Feature Suite
// ============================================================================

void main() {
  runApp(const CDSApp());
}

// ----------------------------------------------------------------------------
// 🎨 ZENITH TELEMETRY DESIGN SYSTEM (COLORS & TYPOGRAPHY)
// ----------------------------------------------------------------------------
class ZenithTheme {
  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF191C22);
  static const Color surfaceContainer = Color(0xFF1D2026);
  static const Color surfaceContainerHigh = Color(0xFF272A31);
  static const Color surfaceLowest = Color(0xFF0B0E14);
  
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color primaryFixedDim = Color(0xFF00DBE9);
  static const Color onPrimary = Color(0xFF00363A);
  
  static const Color errorRed = Color(0xFFFFB4AA);
  static const Color errorContainerRed = Color(0xFF93000A);
  static const Color secondaryRed = Color(0xFFC5020B);
  
  static const Color tertiaryGreen = Color(0xFF72FE88);
  static const Color tertiaryContainerGreen = Color(0xFF006E28);
  
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  static TextStyle displayTelemetry({Color color = primaryCyan}) => TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: -1.2,
        color: color,
      );

  static TextStyle dataLabel({Color color = onSurfaceVariant}) => TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: color,
      );

  static TextStyle dataValue({Color color = onSurface}) => TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodySm({Color color = onSurfaceVariant}) => TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static BoxDecoration glowBoxDecoration({Color color = primaryCyan}) => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      );
}

// ----------------------------------------------------------------------------
// 📊 DATA MODELS
// ----------------------------------------------------------------------------
class Profile {
  final String profileId;
  final String name;
  final int age;
  final int weightKg;
  final String bloodGroup;
  final String emergencyContact;
  final String vehicleRegNumber;
  final String allergies;
  final String conditions;
  final String implantedDevices;
  final bool isDriver;
  bool isSelectedForTrip;

  Profile({
    required this.profileId,
    required this.name,
    required this.age,
    this.weightKg = 60,
    required this.bloodGroup,
    required this.emergencyContact,
    this.vehicleRegNumber = '',
    this.allergies = '',
    this.conditions = '',
    this.implantedDevices = '',
    this.isDriver = false,
    this.isSelectedForTrip = true,
  });
}

class BleDevice {
  final String id;
  final String name;
  final String hwRev;
  final int rssi;
  final bool isSignalGood;

  BleDevice({
    required this.id,
    required this.name,
    required this.hwRev,
    required this.rssi,
    required this.isSignalGood,
  });
}

// ----------------------------------------------------------------------------
// 🚀 MAIN APPLICATION ROOT
// ----------------------------------------------------------------------------
class CDSApp extends StatelessWidget {
  const CDSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zenith Vehicle Lifeline',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ZenithTheme.background,
        primaryColor: ZenithTheme.primaryCyan,
        colorScheme: const ColorScheme.dark(
          primary: ZenithTheme.primaryCyan,
          surface: ZenithTheme.surface,
          background: ZenithTheme.background,
          error: ZenithTheme.secondaryRed,
        ),
        fontFamily: 'Inter',
      ),
      home: const OnboardingScreen(),
    );
  }
}

// ============================================================================
// 📱 SCREEN 1: ZENITH GATEWAY (ONBOARDING & LOGIN)
// ============================================================================
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // Hero Branding
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: ZenithTheme.glowBoxDecoration(),
                      child: const Icon(
                        Icons.speed,
                        color: ZenithTheme.primaryCyan,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ZENITH',
                      style: ZenithTheme.displayTelemetry(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'VEHICLE LIFELINE',
                      style: ZenithTheme.dataLabel(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Feature Cards
              _buildFeatureCard(
                icon: Icons.bluetooth,
                iconColor: ZenithTheme.primaryCyan,
                title: 'Automated BLE Crash Detection',
                subtitle: 'Instantaneous multi-sensor impact analysis.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.local_hospital,
                iconColor: ZenithTheme.errorRed,
                title: 'Instant ICU Triage Dispatch',
                subtitle: 'Direct routing to nearest specialized medical facility.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.lock_outline,
                iconColor: ZenithTheme.tertiaryGreen,
                title: 'Encrypted Medical Data Privacy',
                subtitle: 'End-to-end encryption for critical patient history.',
              ),
              const SizedBox(height: 32),

              // Phone Authentication Form
              Text(
                'OPERATOR ID / PHONE',
                style: ZenithTheme.dataLabel(),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: ZenithTheme.surfaceLowest,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: ZenithTheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: ZenithTheme.surfaceContainerHigh,
                        value: _selectedCountryCode,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        style: ZenithTheme.dataValue(),
                        items: ['+1', '+91', '+44', '+49']
                            .map((code) => DropdownMenuItem(
                                  value: code,
                                  child: Text(code),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCountryCode = val);
                        },
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: ZenithTheme.outlineVariant,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: ZenithTheme.dataValue(),
                        decoration: const InputDecoration(
                          hintText: 'Enter mobile number',
                          hintStyle: TextStyle(color: ZenithTheme.onSurfaceVariant, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Request OTP Button
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() => _isLoading = true);
                        Future.delayed(const Duration(milliseconds: 600), () {
                          if (mounted) {
                            setState(() => _isLoading = false);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileSetupScreen(),
                              ),
                            );
                          }
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ZenithTheme.primaryCyan,
                  foregroundColor: ZenithTheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: ZenithTheme.onPrimary),
                      )
                    : Text(
                        'REQUEST OTP',
                        style: ZenithTheme.dataValue(color: ZenithTheme.onPrimary)
                            .copyWith(letterSpacing: 1.2),
                      ),
              ),
              const SizedBox(height: 16),

              // Demo Override Button
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const DashboardScreen()),
                    );
                  },
                  child: Text(
                    'INITIATE DEMO OVERRIDE',
                    style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan).copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZenithTheme.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: ZenithTheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ZenithTheme.dataValue()),
                const SizedBox(height: 2),
                Text(subtitle, style: ZenithTheme.bodySm()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 📱 SCREEN 2: PROFILE SETUP (SEC_01 DEMOGRAPHICS / SEC_02 ROLE / SEC_03 FLAGS)
// ============================================================================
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

  String _bloodGroup = 'O+';
  bool _isDriver = true;
  bool _flagAllergies = false;
  bool _flagCardiac = false;
  bool _flagImplants = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: AppBar(
        backgroundColor: ZenithTheme.surfaceLowest,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ZenithTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ZenithTheme.primaryCyan.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.speed, size: 14, color: ZenithTheme.primaryCyan),
                  const SizedBox(width: 6),
                  Text('TELEM_STAT_v4.2', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
                ],
              ),
            ),
            const Spacer(),
            const Icon(Icons.signal_cellular_alt, size: 18, color: ZenithTheme.primaryCyan),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Personal Medical & Lifeline Profile Setup',
              style: ZenithTheme.dataValue().copyWith(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              'Initialize operator parameters. Precision data required for emergency response routing.',
              style: ZenithTheme.bodySm(),
            ),
            const SizedBox(height: 20),

            // SEC_01 // DEMOGRAPHICS
            _buildSectionHeader('SEC_01 // DEMOGRAPHICS'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ZenithTheme.outlineVariant),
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
                                color: ZenithTheme.surfaceLowest,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: ZenithTheme.outlineVariant),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  dropdownColor: ZenithTheme.surfaceContainerHigh,
                                  isExpanded: true,
                                  value: _bloodGroup,
                                  style: ZenithTheme.dataValue(),
                                  items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                      .toList(),
                                  onChanged: (v) => setState(() => _bloodGroup = v!),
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
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ZenithTheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isDriver = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _isDriver ? ZenithTheme.primaryCyan : ZenithTheme.surfaceLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _isDriver ? ZenithTheme.primaryCyan : ZenithTheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_car,
                              color: _isDriver ? ZenithTheme.onPrimary : ZenithTheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'DRIVER',
                              style: ZenithTheme.dataValue(
                                color: _isDriver ? ZenithTheme.onPrimary : ZenithTheme.onSurfaceVariant,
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
                          color: !_isDriver ? ZenithTheme.primaryCyan : ZenithTheme.surfaceLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: !_isDriver ? ZenithTheme.primaryCyan : ZenithTheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.airline_seat_recline_normal,
                              color: !_isDriver ? ZenithTheme.onPrimary : ZenithTheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'PASSENGER',
                              style: ZenithTheme.dataValue(
                                color: !_isDriver ? ZenithTheme.onPrimary : ZenithTheme.onSurfaceVariant,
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
                const Icon(Icons.warning_amber_rounded, color: ZenithTheme.secondaryRed, size: 18),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ZenithTheme.outlineVariant),
              ),
              child: Column(
                children: [
                  _buildMedicalCheckbox(
                    title: 'Known Severe Allergies',
                    desc: 'Includes anaphylaxis risks (e.g., penicillin, latex, specific venoms).',
                    value: _flagAllergies,
                    onChanged: (v) => setState(() => _flagAllergies = v!),
                  ),
                  const Divider(color: ZenithTheme.outlineVariant),
                  _buildMedicalCheckbox(
                    title: 'Chronic Cardiac Conditions',
                    desc: 'Arrhythmia, previous myocardial infarction, or hypertension requiring acute meds.',
                    value: _flagCardiac,
                    onChanged: (v) => setState(() => _flagCardiac = v!),
                  ),
                  const Divider(color: ZenithTheme.outlineVariant),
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
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                );
              },
              icon: const Icon(Icons.stars, color: Colors.white),
              label: Text(
                'SAVE & INITIALIZE LIFELINE',
                style: ZenithTheme.dataValue(color: Colors.white).copyWith(letterSpacing: 1.2),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ZenithTheme.secondaryRed,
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
      child: Text(title, style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(label, style: ZenithTheme.dataLabel());
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: ZenithTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: ZenithTheme.outlineVariant),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: ZenithTheme.dataValue(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: ZenithTheme.onSurfaceVariant, fontSize: 13),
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
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      activeColor: ZenithTheme.primaryCyan,
      checkColor: ZenithTheme.onPrimary,
      title: Text(title, style: ZenithTheme.dataValue()),
      subtitle: Text(desc, style: ZenithTheme.bodySm()),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}

// ============================================================================
// 📱 SCREEN 3: MAIN TELEMATIC LIFELINE DASHBOARD
// ============================================================================
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentSpeed = 68;
  bool _isSosActive = false;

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
      backgroundColor: ZenithTheme.background,
      appBar: AppBar(
        backgroundColor: ZenithTheme.surfaceLowest,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.speed, color: ZenithTheme.primaryCyan, size: 20),
            const SizedBox(width: 8),
            Text('TELEM_STAT_v4.2', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: ZenithTheme.tertiaryContainerGreen,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('DONGLE SYNCED', style: ZenithTheme.dataLabel(color: ZenithTheme.tertiaryGreen)),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Telematics Overview Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: ZenithTheme.glowBoxDecoration(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricWidget('SPEED', '$_currentSpeed km/h', Icons.speed),
                  _buildMetricWidget('G-FORCE', '1.02 G', Icons.sensors),
                  _buildMetricWidget('NETWORK', '4G LTE', Icons.wifi),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Emergency SOS Central Button
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() => _isSosActive = !_isSosActive);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _isSosActive ? '🚨 EMERGENCY SOS ACTIVATED! INGESTING TELEMETRY...' : 'SOS CANCELED',
                      ),
                      backgroundColor: _isSosActive ? ZenithTheme.secondaryRed : ZenithTheme.primaryCyan,
                    ),
                  );
                },
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isSosActive ? ZenithTheme.secondaryRed : ZenithTheme.surfaceContainerHigh,
                    border: Border.all(
                      color: _isSosActive ? ZenithTheme.errorRed : ZenithTheme.primaryCyan,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSosActive ? ZenithTheme.secondaryRed : ZenithTheme.primaryCyan).withOpacity(0.4),
                        blurRadius: 25,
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
                        color: _isSosActive ? Colors.white : ZenithTheme.primaryCyan,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isSosActive ? 'SOS ACTIVE' : 'HOLD SOS',
                        style: ZenithTheme.dataValue(
                          color: _isSosActive ? Colors.white : ZenithTheme.primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Action Quick Modals Navigation Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPassengerModal(context),
                    icon: const Icon(Icons.people_outline, color: ZenithTheme.primaryCyan),
                    label: Text('PASSENGER BANK', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: ZenithTheme.primaryCyan),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openHardwareModal(context),
                    icon: const Icon(Icons.bluetooth_searching, color: ZenithTheme.primaryCyan),
                    label: Text('BLE PAIRING', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: ZenithTheme.primaryCyan),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
        Icon(icon, color: ZenithTheme.primaryCyan, size: 20),
        const SizedBox(height: 4),
        Text(label, style: ZenithTheme.dataLabel()),
        Text(value, style: ZenithTheme.dataValue()),
      ],
    );
  }

  void _openPassengerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PassengerBankModal(manifest: _manifest),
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

// ============================================================================
// 📱 SCREEN 4: PASSENGER MANIFEST SELECTOR (PASSENGER BANK MODAL)
// ============================================================================
class PassengerBankModal extends StatefulWidget {
  final List<Profile> manifest;
  const PassengerBankModal({Key? key, required this.manifest}) : super(key: key);

  @override
  State<PassengerBankModal> createState() => _PassengerBankModalState();
}

class _PassengerBankModalState extends State<PassengerBankModal> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: ZenithTheme.surfaceLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: ZenithTheme.primaryCyan, width: 2)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.people, color: ZenithTheme.primaryCyan, size: 18),
              const SizedBox(width: 6),
              Text('TELEM_STAT_v4.2', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: ZenithTheme.onSurfaceVariant),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            'Passenger Manifest Selector',
            style: ZenithTheme.dataValue().copyWith(fontSize: 18),
          ),
          Text(
            'SELECT OCCUPANTS FOR TRIP SYNCHRONIZATION',
            style: ZenithTheme.dataLabel(),
          ),
          const SizedBox(height: 12),

          // + ADD NEW button
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 16, color: ZenithTheme.primaryCyan),
              label: Text('+ ADD NEW', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: ZenithTheme.primaryCyan),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Passenger Cards
          Expanded(
            child: ListView.separated(
              itemCount: widget.manifest.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final p = widget.manifest[idx];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ZenithTheme.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: p.isSelectedForTrip ? ZenithTheme.primaryCyan : ZenithTheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: p.isSelectedForTrip,
                            activeColor: ZenithTheme.primaryCyan,
                            checkColor: ZenithTheme.onPrimary,
                            onChanged: (val) {
                              setState(() => p.isSelectedForTrip = val ?? false);
                            },
                          ),
                          Text('ID: ${p.profileId}', style: ZenithTheme.dataLabel()),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: ZenithTheme.surfaceContainerHigh,
                              border: Border.all(color: ZenithTheme.outlineVariant),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text('BLOOD ${p.bloodGroup}', style: ZenithTheme.dataLabel(color: Colors.white)),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 44.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: ZenithTheme.dataValue()),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text('AGE: ${p.age}', style: ZenithTheme.bodySm()),
                                const SizedBox(width: 16),
                                Text('WEIGHT_KG: ${p.weightKg}', style: ZenithTheme.bodySm()),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (p.allergies.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ZenithTheme.errorContainerRed,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Text(
                                  'ALLERGY: ${p.allergies.toUpperCase()}',
                                  style: ZenithTheme.dataLabel(color: ZenithTheme.errorRed),
                                ),
                              )
                            else
                              Text('NO_MEDICAL_FLAGS', style: ZenithTheme.dataLabel()),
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
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.sync, color: Colors.white),
            label: Text(
              'CONFIRM TRIP MANIFEST & SYNC',
              style: ZenithTheme.dataValue(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ZenithTheme.secondaryRed,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 📱 SCREEN 5: ZENITH DONGLE BLE PAIR (HARDWARE PROXIMITY MODAL)
// ============================================================================
class ProximityModal extends StatefulWidget {
  const ProximityModal({Key? key}) : super(key: key);

  @override
  State<ProximityModal> createState() => _ProximityModalState();
}

class _ProximityModalState extends State<ProximityModal> {
  final List<BleDevice> _devices = [
    BleDevice(id: '9482', name: 'ZENITH-DONGLE-9482', hwRev: 'HW_REV_2.1', rssi: -58, isSignalGood: true),
    BleDevice(id: '1184', name: 'ZENITH-DONGLE-1184', hwRev: 'HW_REV_1.0', rssi: -89, isSignalGood: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: ZenithTheme.surfaceLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: ZenithTheme.primaryCyan, width: 2)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Zenith Hardware Dongle BLE Pair',
                style: ZenithTheme.dataValue(color: ZenithTheme.primaryCyan),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: ZenithTheme.onSurfaceVariant),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Central Radar Scanning Animation Box
          Center(
            child: Container(
              width: 140,
              height: 140,
              decoration: ZenithTheme.glowBoxDecoration(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.usb, size: 40, color: ZenithTheme.primaryCyan),
                  const SizedBox(height: 8),
                  Text('SCANNING...', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text('DISCOVERED DEVICES', style: ZenithTheme.dataLabel()),
          const SizedBox(height: 10),

          // Discovered BLE Devices List
          Expanded(
            child: ListView.separated(
              itemCount: _devices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final dev = _devices[idx];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ZenithTheme.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: ZenithTheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bluetooth, color: ZenithTheme.primaryCyan),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dev.name, style: ZenithTheme.dataValue()),
                          Text(dev.hwRev, style: ZenithTheme.dataLabel()),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${dev.rssi} dBm', style: ZenithTheme.dataValue()),
                          Icon(
                            dev.isSignalGood ? Icons.network_cell : Icons.signal_cellular_alt_1_bar,
                            color: dev.isSignalGood ? ZenithTheme.tertiaryGreen : ZenithTheme.secondaryRed,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Manual Entry Button
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: ZenithTheme.primaryCyan),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text('MANUAL ENTRY', style: ZenithTheme.dataLabel(color: ZenithTheme.primaryCyan)),
          ),
        ],
      ),
    );
  }
}
