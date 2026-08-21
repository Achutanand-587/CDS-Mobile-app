import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/zenith_theme.dart';
import '../../services/sos_service.dart';
import '../../services/telemetry_service.dart';

class SosCard extends StatefulWidget {
  const SosCard({Key? key}) : super(key: key);

  @override
  State<SosCard> createState() => _SosCardState();
}

class _SosCardState extends State<SosCard> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sosService = context.watch<SosService>();
    final telemetryService = context.watch<TelemetryService>();
    final isSosActive = sosService.isSosActive;
    final isActivating = sosService.isActivating;
    final progress = sosService.activationProgress;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 220),
      decoration: BoxDecoration(
        color: isSosActive ? ZenithTheme.emergencyRed : ZenithTheme.primaryPurple,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isSosActive ? ZenithTheme.sosGlowRed : ZenithTheme.sosGlowPurple,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background subtle radial pattern
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: isSosActive
                  ? _buildActiveEmergencyContent(context, sosService, telemetryService)
                  : _buildNormalSosContent(context, sosService, isActivating, progress),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNormalSosContent(
    BuildContext context,
    SosService sosService,
    bool isActivating,
    double progress,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Interactive SOS Center Button
        GestureDetector(
          onTapDown: (_) => sosService.startHoldActivation(),
          onTapUp: (_) => sosService.cancelHoldActivation(),
          onTapCancel: () => sosService.cancelHoldActivation(),
          onLongPress: () => sosService.triggerSos(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Glowing Rings matching screenshot
              Container(
                width: 155,
                height: 155,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 3.5,
                  ),
                ),
              ),

              // Progress Indicator when holding
              if (isActivating)
                SizedBox(
                  width: 165,
                  height: 165,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),

              // Inner Center Circle
              Container(
                width: 125,
                height: 125,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.85),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isActivating ? 'Activating...' : 'Hold SOS',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),
        Text(
          'Press & hold 1.5s in an emergency',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.75),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveEmergencyContent(
    BuildContext context,
    SosService sosService,
    TelemetryService telemetryService,
  ) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Emergency Header Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning_rounded, size: 16, color: ZenithTheme.emergencyRed),
                    SizedBox(width: 5),
                    Text(
                      'SOS ACTIVE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: ZenithTheme.emergencyRed,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            'EMERGENCY BROADCASTING',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Vehicle telemetry & medical data sent to EMS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),

          const SizedBox(height: 14),

          // Emergency Telemetry Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEmergencyPill('SPEED', '${telemetryService.speed} km/h'),
                Container(width: 1, height: 26, color: Colors.white.withOpacity(0.25)),
                _buildEmergencyPill('G-FORCE', '${telemetryService.gForce} G'),
                Container(width: 1, height: 26, color: Colors.white.withOpacity(0.25)),
                _buildEmergencyPill('NETWORK', telemetryService.network),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Resolve / Cancel Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => sosService.resolveSos(),
              icon: const Icon(Icons.check_circle_outline_rounded, color: ZenithTheme.emergencyRed, size: 18),
              label: const Text(
                'RESOLVE EMERGENCY / CANCEL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 0.8,
                  color: ZenithTheme.emergencyRed,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ZenithTheme.emergencyRed,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyPill(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Colors.white.withOpacity(0.8),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
