import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/member_service.dart';
import '../theme/zenith_theme.dart';
import 'member_detail_modal.dart';

class SearchModal extends StatefulWidget {
  const SearchModal({Key? key}) : super(key: key);

  @override
  State<SearchModal> createState() => _SearchModalState();
}

class _SearchModalState extends State<SearchModal> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memberService = context.watch<MemberService>();
    final allMembers = memberService.allMembers;

    final filteredMembers = _query.isEmpty
        ? allMembers
        : allMembers.where((m) {
            final q = _query.toLowerCase();
            return m.name.toLowerCase().contains(q) ||
                m.bloodGroup.toLowerCase().contains(q) ||
                m.allergies.toLowerCase().contains(q) ||
                m.conditions.toLowerCase().contains(q);
          }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: ZenithTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4.5,
            decoration: BoxDecoration(
              color: ZenithTheme.borderLight,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search members, blood groups, allergies...',
                prefixIcon: const Icon(Icons.search_rounded, color: ZenithTheme.textSecondary),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: ZenithTheme.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ZenithTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ZenithTheme.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ZenithTheme.primaryPurple, width: 1.5),
                ),
              ),
              onChanged: (val) => setState(() => _query = val.trim()),
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: ZenithTheme.borderLight),

          // Results List
          Expanded(
            child: filteredMembers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 48, color: ZenithTheme.textTertiary),
                        const SizedBox(height: 8),
                        Text(
                          'No matching members or records found',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ZenithTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: filteredMembers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final member = filteredMembers[index];
                      return ListTile(
                        onTap: () {
                          Navigator.pop(context);
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => MemberDetailModal(member: member),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: ZenithTheme.borderLight),
                        ),
                        tileColor: ZenithTheme.background,
                        leading: CircleAvatar(
                          backgroundColor: member.isSelectedForTrip
                              ? ZenithTheme.primaryPurple.withOpacity(0.12)
                              : ZenithTheme.badgePassBg,
                          child: Text(
                            member.bloodGroup.isNotEmpty ? member.bloodGroup : '?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: member.isSelectedForTrip
                                  ? ZenithTheme.primaryPurple
                                  : ZenithTheme.badgePass,
                            ),
                          ),
                        ),
                        title: Text(
                          member.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ZenithTheme.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          member.isSelectedForTrip
                              ? 'Active Passenger • ${member.emergencyContact}'
                              : 'Past Passenger • ${member.emergencyContact}',
                          style: const TextStyle(fontSize: 12, color: ZenithTheme.textSecondary),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: ZenithTheme.textTertiary,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
