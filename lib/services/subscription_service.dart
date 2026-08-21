import 'package:flutter/foundation.dart';

class SubscriptionPlan {
  final String id;
  final String title;
  final String subtitle;
  final double pricePerMonth;
  final String riskRewardTier;
  final List<String> benefits;
  final bool isPopular;

  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pricePerMonth,
    required this.riskRewardTier,
    required this.benefits,
    this.isPopular = false,
  });
}

class SubscriptionService extends ChangeNotifier {
  String _activePlanId = 'plan_pro';
  double _safetyScore = 94.5;
  double _cashbackEarned = 142.50;
  int _activeSubsCount = 45; // Matches screenshot dashboard badge "Active Subs: 45"

  String get activePlanId => _activePlanId;
  double get safetyScore => _safetyScore;
  double get cashbackEarned => _cashbackEarned;
  int get activeSubsCount => _activeSubsCount;

  final List<SubscriptionPlan> plans = const [
    SubscriptionPlan(
      id: 'plan_basic',
      title: 'Zenith Basic Shield',
      subtitle: 'Essential Vehicle SOS & Emergency Dispatch',
      pricePerMonth: 9.99,
      riskRewardTier: '5% Safe Driving Cashback',
      benefits: [
        'One-Touch SOS Emergency Trigger',
        'Up to 2 Registered Vehicle Members',
        'Standard SMS Emergency Dispatch',
        'Manual Telemetry Logging',
      ],
    ),
    SubscriptionPlan(
      id: 'plan_pro',
      title: 'Zenith Pro Guardian',
      subtitle: 'Real-Time Telemetry & Medical Cloud Sync',
      pricePerMonth: 19.99,
      riskRewardTier: '15% Safe Driving Cashback & Rewards',
      isPopular: true,
      benefits: [
        'All Basic Shield Features',
        'Direct Arduino UNO Q Telemetry Stream',
        'Unlimited Active & Past Members Vault',
        'Emergency Medical Cloud Encryption',
        'G-Force & Crash Detection Alerts',
      ],
    ),
    SubscriptionPlan(
      id: 'plan_elite',
      title: 'Zenith Elite Lifeline',
      subtitle: 'Autonomous Emergency Bridge & Priority Dispatch',
      pricePerMonth: 29.99,
      riskRewardTier: '30% Maximum Risk/Reward Safety Rebate',
      benefits: [
        'All Pro Guardian Features',
        'Priority 911 / EMS Direct Data Ingestion',
        'Zero-Latency Bluetooth Beacon Broadcast',
        'VIP Family Travel Insurance Coverage',
        'Automated Safe Driver Premium Discounts',
      ],
    ),
  ];

  SubscriptionPlan get activePlan =>
      plans.firstWhere((p) => p.id == _activePlanId, orElse: () => plans[1]);

  void selectPlan(String planId) {
    if (_activePlanId != planId) {
      _activePlanId = planId;
      notifyListeners();
    }
  }
}
