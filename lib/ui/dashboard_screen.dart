import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/zenith_theme.dart';
import '../services/telemetry_service.dart';
import '../services/sos_service.dart';
import '../services/member_service.dart';
import '../services/subscription_service.dart';
import 'components/zenith_header.dart';
import 'components/zenith_drawer.dart';
import 'components/telemetry_pill.dart';
import 'components/sos_card.dart';
import 'components/resource_card.dart';
import 'screens/bluetooth_screen.dart';
import 'screens/active_members_screen.dart';
import 'screens/medical_records_screen.dart';
import 'screens/past_members_screen.dart';
import 'screens/add_member_screen.dart';
import 'screens/subscription_screen.dart';
import 'screens/resources_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final telemetry = context.watch<TelemetryService>();
    final memberService = context.watch<MemberService>();
    final subService = context.watch<SubscriptionService>();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ZenithTheme.background,
      drawer: const ZenithDrawer(),
      appBar: ZenithHeader(scaffoldKey: _scaffoldKey),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP TELEMETRY CAPSULES (SPEED, G-FORCE, NETWORK)
              Row(
                children: [
                  TelemetryPill(
                    icon: Icons.speed_rounded,
                    label: 'SPEED',
                    value: '${telemetry.speed} km/h',
                    onTap: () => _showTelemetryDetail(context, telemetry),
                  ),
                  const SizedBox(width: 8),
                  TelemetryPill(
                    icon: Icons.sensors_rounded,
                    label: 'G-FORCE',
                    value: '${telemetry.gForce} G',
                    onTap: () => _showTelemetryDetail(context, telemetry),
                  ),
                  const SizedBox(width: 8),
                  TelemetryPill(
                    icon: Icons.wifi_rounded,
                    label: 'NETWORK',
                    value: telemetry.network,
                    onTap: () => _showTelemetryDetail(context, telemetry),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 2. DASHBOARD TITLE
              const Text(
                'Your Dashboard',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ZenithTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 14),

              // 3. MAIN SOS EMERGENCY CARD (Purple -> RED dynamic shift)
              const SosCard(),

              const SizedBox(height: 22),

              // 4. RESOURCES SECTION HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Your Resources',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ZenithTheme.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  // "View All" soft pink pill button matching screenshot
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ResourcesScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: ZenithTheme.telemetryPillBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ZenithTheme.telemetryPillBorder.withOpacity(0.4)),
                        ),
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // 5. 2x3 RESOURCE GRID MATCHING REFERENCE SCREENSHOT
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                childAspectRatio: 0.74,
                children: [
                  // Row 1 - Card 1: Bluetooth
                  ResourceCard(
                    iconWidget: Container(
                      width: 36,
                      height: 36,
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

                  // Row 1 - Card 2: Active Members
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

                  // Row 1 - Card 3: Medical Details
                  ResourceCard(
                    iconWidget: Container(
                      width: 36,
                      height: 36,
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

                  // Row 2 - Card 4: Pass Members (Past Members from last ride)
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

                  // Row 2 - Card 5: Add Members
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

                  // Row 2 - Card 6: Subscriptions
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

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showTelemetryDetail(BuildContext context, TelemetryService telemetry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: ZenithTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ZenithTheme.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Arduino UNO Q Telemetry Stream',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.speed_rounded, color: ZenithTheme.primaryPurple),
              title: const Text('Ground Speed'),
              trailing: Text(
                '${telemetry.speed} km/h',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.sensors_rounded, color: ZenithTheme.primaryPurple),
              title: const Text('Lateral & Longitudinal G-Force'),
              trailing: Text(
                '${telemetry.gForce} G',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.wifi_rounded, color: ZenithTheme.primaryPurple),
              title: const Text('Carrier / Cellular Network'),
              trailing: Text(
                telemetry.network,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
