import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/zenith_theme.dart';
import '../../services/auth_service.dart';
import '../../services/telemetry_service.dart';
import '../screens/bluetooth_screen.dart';
import '../screens/active_members_screen.dart';
import '../screens/past_members_screen.dart';
import '../screens/medical_records_screen.dart';
import '../screens/add_member_screen.dart';
import '../screens/subscription_screen.dart';
import '../screens/resources_screen.dart';
import '../onboarding_screen.dart';

class ZenithDrawer extends StatelessWidget {
  const ZenithDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final telemetry = context.watch<TelemetryService>();

    return Drawer(
      backgroundColor: ZenithTheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: ZenithTheme.background,
                border: Border(bottom: BorderSide(color: ZenithTheme.borderLight)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ZenithTheme.primaryPurple,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(Icons.shield_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ZENITH',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Vehicle Lifeline System',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ZenithTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Live Telemetry Status Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ZenithTheme.telemetryPillBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ZenithTheme.telemetryPillBorder.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF00A854),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Arduino Bridge',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ZenithTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${telemetry.speed} km/h • ${telemetry.network}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: ZenithTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  _buildDrawerItem(
                    context,
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    onTap: () => Navigator.pop(context),
                    isSelected: true,
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.bluetooth_searching_rounded,
                    title: 'Bluetooth & Hardware',
                    badge: 'Arduino UNO Q',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BluetoothScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.people_rounded,
                    title: 'Active Members (Onboard)',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ActiveMembersScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.medical_information_rounded,
                    title: 'Medical Records Vault',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MedicalRecordsScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.badge_outlined,
                    title: 'Past Members (Previous Ride)',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PastMembersScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Add New Member',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddMemberScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.card_membership_rounded,
                    title: 'Subscriptions & Rewards',
                    badge: 'Pro Tier',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.grid_view_rounded,
                    title: 'All Resources',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ResourcesScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: ZenithTheme.borderLight),

            // Logout & Version Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      final auth = context.read<AuthService>();
                      await auth.logout();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18, color: ZenithTheme.emergencyRed),
                    label: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ZenithTheme.emergencyRed,
                      ),
                    ),
                  ),
                  const Text(
                    'v1.0.0+1',
                    style: TextStyle(fontSize: 11, color: ZenithTheme.textTertiary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? badge,
    bool isSelected = false,
  }) {
    return ListTile(
      onTap: onTap,
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: isSelected ? ZenithTheme.primaryPurple.withOpacity(0.08) : Colors.transparent,
      leading: Icon(
        icon,
        size: 20,
        color: isSelected ? ZenithTheme.primaryPurple : ZenithTheme.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? ZenithTheme.primaryPurple : ZenithTheme.textPrimary,
        ),
      ),
      trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: ZenithTheme.primaryPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: ZenithTheme.primaryPurple,
                ),
              ),
            )
          : const Icon(Icons.chevron_right_rounded, size: 18, color: ZenithTheme.textTertiary),
    );
  }
}
