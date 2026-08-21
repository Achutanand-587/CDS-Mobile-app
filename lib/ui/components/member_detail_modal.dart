import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_profile.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';

class MemberDetailModal extends StatelessWidget {
  final Profile member;

  const MemberDetailModal({Key? key, required this.member}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ZenithTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: ZenithTheme.borderLight,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Member Header Card
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: member.isDriver
                    ? ZenithTheme.primaryPurple.withOpacity(0.12)
                    : ZenithTheme.badgePassBg,
                child: Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: member.isDriver
                        ? ZenithTheme.primaryPurple
                        : ZenithTheme.badgePass,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            member.name,
                            style: const TextStyle(
                              fontSize: 19,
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
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: ZenithTheme.primaryPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'DRIVER',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: ZenithTheme.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${member.profileId} • ${member.age} yrs • ${member.weightKg} kg',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ZenithTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Blood Group Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: ZenithTheme.emergencyRedLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ZenithTheme.emergencyRed.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'BLOOD',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: ZenithTheme.emergencyRedDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      member.bloodGroup.isNotEmpty ? member.bloodGroup : 'N/A',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: ZenithTheme.emergencyRedDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const Divider(height: 1, color: ZenithTheme.borderLight),
          const SizedBox(height: 16),

          // Emergency Contact & Vehicle Info
          const Text(
            'EMERGENCY & CONTACT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: ZenithTheme.textTertiary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),

          _buildInfoRow(
            context,
            Icons.phone_in_talk_rounded,
            'Emergency Contact',
            member.emergencyContact.isNotEmpty ? member.emergencyContact : 'None specified',
            actionText: 'CALL',
            onAction: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Dialing ${member.emergencyContact}...'),
                  backgroundColor: ZenithTheme.primaryPurple,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            Icons.directions_car_filled_rounded,
            'Vehicle Registered',
            member.vehicleRegNumber.isNotEmpty ? member.vehicleRegNumber : 'ZN-CAR-2026',
          ),

          const SizedBox(height: 18),

          // Critical Medical Information
          const Text(
            'CRITICAL MEDICAL PROFILE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: ZenithTheme.textTertiary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),

          _buildMedicalCard(
            'Allergies',
            member.allergies.isNotEmpty ? member.allergies : 'No known drug or food allergies',
            isWarning: member.allergies.isNotEmpty && member.allergies.toLowerCase() != 'none',
          ),
          const SizedBox(height: 8),
          _buildMedicalCard(
            'Chronic Conditions',
            member.conditions.isNotEmpty ? member.conditions : 'No chronic conditions reported',
            isWarning: member.conditions.isNotEmpty && member.conditions.toLowerCase() != 'none',
          ),
          const SizedBox(height: 8),
          _buildMedicalCard(
            'Medical Devices / Implants',
            member.implantedDevices.isNotEmpty ? member.implantedDevices : 'None',
            isWarning: member.implantedDevices.isNotEmpty && member.implantedDevices.toLowerCase() != 'none',
          ),

          const SizedBox(height: 24),

          // Trip Presence Toggle Action
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await context.read<MemberService>().toggleMemberTripStatus(member.profileId);
                    Navigator.of(context).pop();
                  },
                  icon: Icon(
                    member.isSelectedForTrip
                        ? Icons.person_remove_rounded
                        : Icons.person_add_alt_1_rounded,
                    size: 18,
                  ),
                  label: Text(
                    member.isSelectedForTrip
                        ? 'Set as Past Member'
                        : 'Add to Active Trip',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: member.isSelectedForTrip
                        ? ZenithTheme.textSecondary
                        : ZenithTheme.primaryPurple,
                    side: BorderSide(
                      color: member.isSelectedForTrip
                          ? ZenithTheme.borderLight
                          : ZenithTheme.primaryPurple,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () async {
                  await context.read<MemberService>().deleteMember(member.profileId);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.delete_outline_rounded, color: ZenithTheme.emergencyRed),
                tooltip: 'Delete Profile',
                style: IconButton.styleFrom(
                  backgroundColor: ZenithTheme.emergencyRedLight,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value,
      {String? actionText, VoidCallback? onAction}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ZenithTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ZenithTheme.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: ZenithTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: ZenithTheme.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: ZenithTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (actionText != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                backgroundColor: ZenithTheme.primaryPurple.withOpacity(0.1),
                foregroundColor: ZenithTheme.primaryPurple,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                actionText,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMedicalCard(String title, String content, {bool isWarning = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isWarning ? ZenithTheme.badgeMedicalBg : ZenithTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWarning
              ? ZenithTheme.badgeMedical.withOpacity(0.3)
              : ZenithTheme.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isWarning ? Icons.report_problem_rounded : Icons.medical_services_outlined,
                size: 14,
                color: isWarning ? ZenithTheme.badgeMedical : ZenithTheme.textTertiary,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isWarning ? ZenithTheme.badgeMedical : ZenithTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isWarning ? ZenithTheme.textPrimary : ZenithTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
