import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'profile_setup_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  String _selectedCountryCode = '+1';
  String? _verificationId;
  bool _codeSent = false;
  bool _isLoading = false;

  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF191C22);
  static const Color surfaceLowest = Color(0xFF0B0E14);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color errorRed = Color(0xFFFFB4AA);
  static const Color tertiaryGreen = Color(0xFF72FE88);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color onSurface = Color(0xFFE1E2EB);

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? const Color(0xFFC5020B) : primaryCyan,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _verifyPhone() async {
    if (_phoneController.text.trim().isEmpty) {
      _showSnack('Please enter your mobile number', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final authService = context.read<AuthService>();
    await authService.verifyPhoneNumber(
      '$_selectedCountryCode${_phoneController.text.trim()}',
      (verificationId, resendToken) {
        if (mounted) {
          setState(() {
            _verificationId = verificationId;
            _codeSent = true;
            _isLoading = false;
          });
          _showSnack('SMS OTP Sent! Enter code 123456');
        }
      },
      onError: (msg) {
        if (mounted) {
          setState(() => _isLoading = false);
          _showSnack(msg, isError: true);
        }
      },
    );
  }

  void _signInWithPhoneOTP() async {
    if (_verificationId == null || _otpController.text.trim().isEmpty) {
      _showSnack('Please enter the 6-digit OTP code', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final authService = context.read<AuthService>();
    final success = await authService.signInWithPhoneOTP(
      _verificationId!,
      _otpController.text.trim(),
      '$_selectedCountryCode${_phoneController.text.trim()}',
    );
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        _showSnack('Mobile Verified Successfully!');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
        );
      } else {
        _showSnack('Invalid OTP code. Try demo code 123456', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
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
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: primaryCyan.withOpacity(0.6)),
                        boxShadow: [
                          BoxShadow(
                            color: primaryCyan.withOpacity(0.25),
                            blurRadius: 15,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.speed, color: primaryCyan, size: 36),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'ZENITH',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1.2,
                        color: primaryCyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'VEHICLE LIFELINE',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Feature Cards
              _buildFeatureCard(
                icon: Icons.bluetooth,
                iconColor: primaryCyan,
                title: 'Automated BLE Crash Detection',
                subtitle: 'Instantaneous multi-sensor impact analysis.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.local_hospital,
                iconColor: errorRed,
                title: 'Instant ICU Triage Dispatch',
                subtitle: 'Direct routing to nearest specialized medical facility.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.lock_outline,
                iconColor: tertiaryGreen,
                title: 'Encrypted Medical Data Privacy',
                subtitle: 'End-to-end encryption for critical patient history.',
              ),
              const SizedBox(height: 32),

              // Authentication Form
              const Text(
                'OPERATOR ID / PHONE',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: surfaceLowest,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: outlineVariant),
                ),
                child: Row(
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: surface,
                        value: _selectedCountryCode,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 15,
                          color: onSurface,
                        ),
                        items: ['+1', '+91', '+44', '+49']
                            .map((code) => DropdownMenuItem(value: code, child: Text(code)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCountryCode = val);
                        },
                      ),
                    ),
                    Container(width: 1, height: 24, color: outlineVariant),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 15,
                          color: onSurface,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Enter mobile number',
                          hintStyle: TextStyle(color: onSurfaceVariant, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_codeSent) ...[
                const Text(
                  'ENTER 6-DIGIT OTP CODE',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: primaryCyan,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: surfaceLowest,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: primaryCyan),
                  ),
                  child: TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 18,
                      letterSpacing: 4,
                      color: primaryCyan,
                    ),
                    decoration: const InputDecoration(
                      hintText: '123456',
                      counterText: '',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Action Buttons
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : (_codeSent ? _signInWithPhoneOTP : _verifyPhone),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  foregroundColor: const Color(0xFF00363A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00363A)),
                      )
                    : Text(
                        _codeSent ? 'VERIFY OTP & CONTINUE' : 'REQUEST OTP',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Color(0xFF00363A),
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // Demo Override
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
                    );
                  },
                  child: const Text(
                    'INITIATE DEMO OVERRIDE',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryCyan,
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
        color: surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: outlineVariant),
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
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
