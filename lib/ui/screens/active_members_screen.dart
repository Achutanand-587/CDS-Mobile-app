import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';
import '../components/member_detail_modal.dart';
import 'add_member_screen.dart';

class ActiveMembersScreen extends StatelessWidget {
  const ActiveMembersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final memberService = context.watch<MemberService>();
    final activeMembers = memberService.activeMembers;

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'ACTIVE MEMBERS',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMemberScreen()),
          );
        },
        backgroundColor: ZenithTheme.primaryPurple,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text(
          'Add Passenger',
          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Hero Banner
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
                      color: ZenithTheme.badgeMembersBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.groups_rounded,
                        size: 30,
                        color: ZenithTheme.badgeMembers,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Currently in Vehicle',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${activeMembers.length} Active Occupants Monitored by Lifeline',
                          style: const TextStyle(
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
              'ONBOARD PASSENGERS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ZenithTheme.textTertiary,
                letterSpacing: 1.0,
              ),
            ),

            const SizedBox(height: 12),

            if (activeMembers.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: ZenithTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ZenithTheme.borderLight),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.person_off_rounded, size: 48, color: ZenithTheme.textTertiary),
                    SizedBox(height: 12),
                    Text(
                      'No Active Passengers Onboard',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tap the button below to add occupants to this trip.',
                      style: TextStyle(fontSize: 12.5, color: ZenithTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activeMembers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final member = activeMembers[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: ZenithTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: ZenithTheme.cardShadowSubtle,
                      border: Border.all(color: ZenithTheme.borderLight),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => MemberDetailModal(member: member),
                        );
                      },
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: member.isDriver
                                ? ZenithTheme.primaryPurple.withOpacity(0.15)
                                : ZenithTheme.badgePassBg,
                            child: Text(
                              member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: member.isDriver
                                    ? ZenithTheme.primaryPurple
                                    : ZenithTheme.badgePass,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00A854),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              member.name,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: ZenithTheme.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (member.isDriver) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: ZenithTheme.primaryPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'DRIVER',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: ZenithTheme.primaryPurple,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Blood: ${member.bloodGroup} • Age: ${member.age} • ${member.emergencyContact}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ZenithTheme.textSecondary,
                          ),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: ZenithTheme.emergencyRedLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              member.bloodGroup,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: ZenithTheme.emergencyRedDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: ZenithTheme.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
