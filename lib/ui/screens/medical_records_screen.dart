import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';
import '../components/member_detail_modal.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({Key? key}) : super(key: key);

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final memberService = context.watch<MemberService>();
    final allMembers = memberService.allMembers;
    final isLoading = memberService.isLoading;

    final filtered = allMembers.where((m) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Critical') {
        return (m.allergies.isNotEmpty && m.allergies.toLowerCase() != 'none') ||
            (m.conditions.isNotEmpty && m.conditions.toLowerCase() != 'none');
      }
      if (_selectedFilter == 'Active Trip') {
        return m.isSelectedForTrip;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'MEDICAL RECORDS',
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: ZenithTheme.primaryPurple))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Banner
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
                            color: ZenithTheme.badgeMedicalBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.folder_shared_rounded,
                              size: 30,
                              color: ZenithTheme.badgeMedical,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Emergency Medical Vault',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: ZenithTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${allMembers.length} Encrypted Clinical Profiles on File',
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

                  const SizedBox(height: 20),

                  // Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', allMembers.length),
                        const SizedBox(width: 8),
                        _buildFilterChip('Active Trip', memberService.activeMembers.length),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Critical',
                          allMembers
                              .where((m) =>
                                  (m.allergies.isNotEmpty && m.allergies.toLowerCase() != 'none') ||
                                  (m.conditions.isNotEmpty && m.conditions.toLowerCase() != 'none'))
                              .length,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (filtered.isEmpty)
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
                          Icon(Icons.medical_services_outlined,
                              size: 48, color: ZenithTheme.textTertiary),
                          SizedBox(height: 12),
                          Text(
                            'No Medical Records in this Filter',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final member = filtered[index];
                        final hasAllergies = member.allergies.isNotEmpty &&
                            member.allergies.toLowerCase() != 'none';
                        final hasConditions = member.conditions.isNotEmpty &&
                            member.conditions.toLowerCase() != 'none';

                        return Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: ZenithTheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: ZenithTheme.cardShadowSubtle,
                            border: Border.all(
                              color: hasAllergies
                                  ? ZenithTheme.badgeMedical.withOpacity(0.35)
                                  : ZenithTheme.borderLight,
                            ),
                          ),
                          child: InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => MemberDetailModal(member: member),
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top row: Name & Blood Group Badge
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            member.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: ZenithTheme.textPrimary,
                                            ),
                                          ),
                                          if (member.isSelectedForTrip) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEDFDF5),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'ONBOARD',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF027A48),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: ZenithTheme.emergencyRedLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        member.bloodGroup,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: ZenithTheme.emergencyRedDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Medical Summary Chips
                                if (hasAllergies) ...[
                                  _buildTagRow(
                                    Icons.warning_amber_rounded,
                                    'Allergies:',
                                    member.allergies,
                                    isWarning: true,
                                  ),
                                  const SizedBox(height: 6),
                                ],

                                if (hasConditions) ...[
                                  _buildTagRow(
                                    Icons.health_and_safety_outlined,
                                    'Conditions:',
                                    member.conditions,
                                  ),
                                  const SizedBox(height: 6),
                                ],

                                _buildTagRow(
                                  Icons.phone_outlined,
                                  'Emergency ICE:',
                                  member.emergencyContact,
                                ),

                                const SizedBox(height: 12),
                                const Divider(height: 1, color: ZenithTheme.borderLight),
                                const SizedBox(height: 8),

                                // Footer: Tap to view details
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'View Complete Record',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: ZenithTheme.primaryPurple,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: ZenithTheme.primaryPurple,
                                    ),
                                  ],
                                ),
                              ],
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

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = label);
      },
      selectedColor: ZenithTheme.primaryPurple,
      backgroundColor: ZenithTheme.surface,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: isSelected ? Colors.white : ZenithTheme.textSecondary,
      ),
      side: BorderSide(
        color: isSelected ? ZenithTheme.primaryPurple : ZenithTheme.borderLight,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildTagRow(IconData icon, String label, String value, {bool isWarning = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 15,
          color: isWarning ? ZenithTheme.badgeMedical : ZenithTheme.textTertiary,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isWarning ? ZenithTheme.badgeMedical : ZenithTheme.textSecondary,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isWarning ? ZenithTheme.emergencyRedDark : ZenithTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
