import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/zenith_theme.dart';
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
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: isError ? ZenithTheme.emergencyRed : ZenithTheme.primaryPurple,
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
          _showSnack('Security Code Dispatched');
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          _showSnack(error, isError: true);
        }
      },
    );
  }

  void _submitOtp() async {
    if (_otpController.text.trim().isEmpty) {
      _showSnack('Please enter the 6-digit code', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final authService = context.read<AuthService>();
    final success = await authService.signInWithOTP(
      _verificationId ?? 'mock_verification_id',
      _otpController.text.trim(),
    );
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
        );
      } else {
        _showSnack('Invalid verification code', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Brand Icon & Badge
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: ZenithTheme.primaryPurple,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: ZenithTheme.sosGlowPurple,
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'ZENITH',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4.0,
                        color: ZenithTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Vehicle Emergency Lifeline System',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: ZenithTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Card Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: ZenithTheme.cardShadow,
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _codeSent ? 'Enter Security Code' : 'Operator Verification',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: ZenithTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _codeSent
                          ? 'Enter the 6-digit OTP code sent to $_selectedCountryCode ${_phoneController.text}'
                          : 'Enter your registered mobile phone number to authenticate vehicle telematic access.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: ZenithTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (!_codeSent) ...[
                      // Phone Input
                      Container(
                        decoration: BoxDecoration(
                          color: ZenithTheme.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ZenithTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: DropdownButton<String>(
                                value: _selectedCountryCode,
                                underline: const SizedBox(),
                                items: ['+1', '+44', '+91', '+81', '+49']
                                    .map((code) => DropdownMenuItem(
                                          value: code,
                                          child: Text(
                                            code,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCountryCode = val);
                                },
                              ),
                            ),
                            Container(width: 1, height: 28, color: ZenithTheme.borderLight),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: ZenithTheme.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '555-019-2834',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                                  hintStyle: TextStyle(
                                    color: ZenithTheme.textTertiary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Request Code Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _verifyPhone,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ZenithTheme.primaryPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Send Verification Code',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                    ] else ...[
                      // OTP Input
                      Container(
                        decoration: BoxDecoration(
                          color: ZenithTheme.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ZenithTheme.borderLight),
                        ),
                        child: TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 8,
                            color: ZenithTheme.primaryPurple,
                          ),
                          decoration: const InputDecoration(
                            hintText: '••••••',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                            hintStyle: TextStyle(
                              letterSpacing: 8,
                              color: ZenithTheme.textTertiary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Verify OTP Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ZenithTheme.primaryPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Authenticate Access',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => setState(() => _codeSent = false),
                          child: const Text(
                            'Edit Mobile Number',
                            style: TextStyle(
                              color: ZenithTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Security Footer
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline_rounded, size: 15, color: ZenithTheme.textTertiary),
                    const SizedBox(width: 6),
                    Text(
                      'AES-256 GCM Encrypted Telematics',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: ZenithTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
