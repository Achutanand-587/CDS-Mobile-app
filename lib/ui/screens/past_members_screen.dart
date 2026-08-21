import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';
import '../components/member_detail_modal.dart';

class PastMembersScreen extends StatelessWidget {
  const PastMembersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final memberService = context.watch<MemberService>();
    final pastMembers = memberService.pastMembers;

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'PAST MEMBERS',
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
                      color: ZenithTheme.badgePassBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.history_edu_rounded,
                        size: 30,
                        color: ZenithTheme.badgePass,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Previous Ride Manifest',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${pastMembers.length} Passengers from Previous Trips (Offboard)',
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
              'PASSENGERS FROM PREVIOUS RIDES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ZenithTheme.textTertiary,
                letterSpacing: 1.0,
              ),
            ),

            const SizedBox(height: 12),

            if (pastMembers.isEmpty)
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
                    Icon(Icons.history_rounded, size: 48, color: ZenithTheme.textTertiary),
                    SizedBox(height: 12),
                    Text(
                      'No Past Members Found',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'All registered passengers are currently active in the vehicle.',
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
                itemCount: pastMembers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final member = pastMembers[index];
                  final lastRideText = index == 0
                      ? 'Last ride: Today, 8:45 AM'
                      : index == 1
                          ? 'Last ride: Yesterday'
                          : 'Last ride: 3 days ago';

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
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: ZenithTheme.badgePassBg,
                        child: Text(
                          member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ZenithTheme.badgePass,
                          ),
                        ),
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: ZenithTheme.textPrimary,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lastRideText,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: ZenithTheme.primaryPurple,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Blood: ${member.bloodGroup} • ${member.emergencyContact}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ZenithTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () async {
                          await memberService.toggleMemberTripStatus(member.profileId);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${member.name} added to current active trip!'),
                                backgroundColor: ZenithTheme.primaryPurple,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ZenithTheme.badgePassBg,
                          foregroundColor: ZenithTheme.badgePass,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Re-Add',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
