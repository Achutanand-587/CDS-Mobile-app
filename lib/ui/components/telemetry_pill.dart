import 'package:flutter/material.dart';
import '../theme/zenith_theme.dart';

class TelemetryPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool isAlert;

  const TelemetryPill({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.isAlert = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: isAlert ? ZenithTheme.emergencyRedLight : ZenithTheme.telemetryPillBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isAlert
                    ? ZenithTheme.emergencyRed.withOpacity(0.4)
                    : ZenithTheme.telemetryPillBorder.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Icon(
                  icon,
                  size: 17,
                  color: isAlert ? ZenithTheme.emergencyRedDark : ZenithTheme.telemetryIconColor,
                ),
                const SizedBox(height: 3),
                // Label (Uppercase, small, bold)
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: isAlert
                        ? ZenithTheme.emergencyRedDark
                        : ZenithTheme.textSecondary.withOpacity(0.85),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                // Value
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isAlert ? ZenithTheme.emergencyRedDark : ZenithTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
