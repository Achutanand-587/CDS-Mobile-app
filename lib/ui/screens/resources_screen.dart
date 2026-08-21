import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/member_service.dart';
import '../../services/subscription_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';
import '../components/resource_card.dart';
import 'bluetooth_screen.dart';
import 'active_members_screen.dart';
import 'medical_records_screen.dart';
import 'past_members_screen.dart';
import 'add_member_screen.dart';
import 'subscription_screen.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final memberService = context.watch<MemberService>();
    final subService = context.watch<SubscriptionService>();

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'ALL RESOURCES',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: ZenithTheme.cardShadow,
                border: Border.all(color: ZenithTheme.borderLight),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: ZenithTheme.telemetryPillBg,
                    child: Icon(Icons.grid_view_rounded, color: ZenithTheme.primaryPurple, size: 28),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vehicle Lifeline Hub',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'All emergency, member, hardware, and safety modules',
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

            const Text(
              'PRIMARY MODULES (6)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ZenithTheme.textTertiary,
                letterSpacing: 1.0,
              ),
            ),

            const SizedBox(height: 14),

            // 2x3 Grid matching dashboard
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
              children: [
                // 1. Bluetooth
                ResourceCard(
                  iconWidget: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: ZenithTheme.badgeBluetoothBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bluetooth_rounded, color: ZenithTheme.badgeBluetooth, size: 22),
                  ),
                  title: 'Bluetooth',
                  subtitle: 'Connections',
                  value: '3',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BluetoothScreen()),
                  ),
                ),

                // 2. Active Members
                ResourceCard(
                  iconWidget: const Icon(Icons.groups_rounded, color: ZenithTheme.badgeMembers, size: 36),
                  title: 'Active Members',
                  subtitle: 'Total',
                  value: '${memberService.totalActiveCount}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ActiveMembersScreen()),
                  ),
                ),

                // 3. Medical Details
                ResourceCard(
                  iconWidget: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8D6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFC08A3E).withOpacity(0.4)),
                    ),
                    child: const Center(
                      child: Icon(Icons.add_rounded, color: ZenithTheme.badgeMedical, size: 22),
                    ),
                  ),
                  title: 'Medical Details',
                  subtitle: 'Records',
                  value: '${memberService.totalMedicalRecordsCount}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MedicalRecordsScreen()),
                  ),
                ),

                // 4. Pass Members
                ResourceCard(
                  iconWidget: const Icon(Icons.badge_outlined, color: ZenithTheme.badgePass, size: 36),
                  title: 'Pass Members',
                  subtitle: 'Pass Holders:',
                  value: '${memberService.totalPastCount}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PastMembersScreen()),
                  ),
                ),

                // 5. Add Members
                ResourceCard(
                  iconWidget: const Icon(Icons.person_add_alt_1_rounded, color: ZenithTheme.badgeAdd, size: 36),
                  title: 'Add Members',
                  subtitle: 'Added This Month:',
                  value: '${memberService.addedThisMonthCount}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddMemberScreen()),
                  ),
                ),

                // 6. Subscriptions
                ResourceCard(
                  iconWidget: const Icon(Icons.sync_alt_rounded, color: ZenithTheme.badgeSub, size: 34),
                  title: 'Subscriptions',
                  subtitle: 'Active Subs:',
                  value: '${subService.activeSubsCount}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
