import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/subscription_service.dart';
import '../theme/zenith_theme.dart';
import '../components/zenith_header.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subService = context.watch<SubscriptionService>();
    final activePlan = subService.activePlan;
    final plans = subService.plans;

    return Scaffold(
      backgroundColor: ZenithTheme.background,
      appBar: const ZenithHeader(
        showBackButton: true,
        title: 'SUBSCRIPTION',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // "LOW RISK, HIGH REWARDS" Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: ZenithTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF72FE88).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF72FE88).withOpacity(0.4)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_user_rounded, color: Color(0xFF72FE88), size: 14),
                            SizedBox(width: 4),
                            Text(
                              'SAFETY REWARDS ACTIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF72FE88),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${subService.activeSubsCount} Active Subs',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'LOW RISK, HIGH REWARDS',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Safe driving telemetry automatically reduces insurance premiums and unlocks monthly emergency cashback rewards.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.85),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Score and Cashback Row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatPill('TELEMATIC SAFETY INDEX', '${subService.safetyScore} / 100'),
                        Container(width: 1, height: 30, color: Colors.white.withOpacity(0.15)),
                        _buildStatPill('CASHBACK EARNED', '\$${subService.cashbackEarned.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Active Plan Card
            const Text(
              'CURRENT SUBSCRIPTION',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ZenithTheme.textTertiary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ZenithTheme.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: ZenithTheme.cardShadowSubtle,
                border: Border.all(color: ZenithTheme.primaryPurple, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activePlan.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: ZenithTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activePlan.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: ZenithTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: ZenithTheme.badgeSubBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '\$${activePlan.pricePerMonth.toStringAsFixed(2)}/mo',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: ZenithTheme.badgeSub,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: ZenithTheme.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars_rounded, color: Color(0xFFEAA200), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            activePlan.riskRewardTier,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ZenithTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Available Plans Comparison
            const Text(
              'AVAILABLE COVERAGE TIERS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ZenithTheme.textTertiary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: plans.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final plan = plans[index];
                final isCurrent = plan.id == activePlan.id;

                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ZenithTheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: ZenithTheme.cardShadowSubtle,
                    border: Border.all(
                      color: isCurrent
                          ? ZenithTheme.primaryPurple
                          : ZenithTheme.borderLight,
                      width: isCurrent ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                plan.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: ZenithTheme.textPrimary,
                                ),
                              ),
                              if (plan.isPopular) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: ZenithTheme.primaryPurple.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'POPULAR',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: ZenithTheme.primaryPurple,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '\$${plan.pricePerMonth.toStringAsFixed(2)}/mo',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: ZenithTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.subtitle,
                        style: const TextStyle(fontSize: 12, color: ZenithTheme.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: ZenithTheme.borderLight),
                      const SizedBox(height: 12),

                      // Plan Benefits List
                      ...plan.benefits.map((b) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded,
                                    size: 16, color: Color(0xFF027A48)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    b,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: ZenithTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),

                      const SizedBox(height: 14),

                      // Select / Active Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isCurrent
                              ? null
                              : () {
                                  subService.selectPlan(plan.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Switched plan to ${plan.title}!'),
                                      backgroundColor: ZenithTheme.primaryPurple,
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCurrent
                                ? ZenithTheme.background
                                : ZenithTheme.primaryPurple,
                            foregroundColor: isCurrent
                                ? ZenithTheme.textSecondary
                                : Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isCurrent ? 'Current Active Tier' : 'Switch to this Plan',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Colors.white.withOpacity(0.75),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
