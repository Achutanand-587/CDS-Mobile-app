import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/auth_service.dart';
import 'services/secure_db_service.dart';
import 'services/ble_service.dart';
import 'services/api_sync_service.dart';
import 'services/telemetry_service.dart';
import 'services/sos_service.dart';
import 'services/member_service.dart';
import 'services/subscription_service.dart';
import 'ui/theme/zenith_theme.dart';
import 'ui/onboarding_screen.dart';
import 'ui/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final secureDbService = SecureDbService();
  await secureDbService.initDb();

  final authService = AuthService();
  final apiSyncService = ApiSyncService();
  final bleService = BleService(apiSyncService, secureDbService);
  final telemetryService = TelemetryService();
  final sosService = SosService(
    bleService: bleService,
    telemetryService: telemetryService,
  );
  final memberService = MemberService(secureDbService);
  final subscriptionService = SubscriptionService();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<SecureDbService>.value(value: secureDbService),
        Provider<BleService>.value(value: bleService),
        Provider<ApiSyncService>.value(value: apiSyncService),
        ChangeNotifierProvider<TelemetryService>.value(value: telemetryService),
        ChangeNotifierProvider<SosService>.value(value: sosService),
        ChangeNotifierProvider<MemberService>.value(value: memberService),
        ChangeNotifierProvider<SubscriptionService>.value(value: subscriptionService),
      ],
      child: const CDSApp(),
    ),
  );
}

class CDSApp extends StatelessWidget {
  const CDSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return MaterialApp(
      title: 'ZENITH',
      debugShowCheckedModeBanner: false,
      theme: ZenithTheme.lightTheme,
      home: FutureBuilder<bool>(
        future: authService.isPermanentlyLoggedIn(),
        builder: (context, futureSnapshot) {
          if (futureSnapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: ZenithTheme.background,
              body: Center(
                child: CircularProgressIndicator(color: ZenithTheme.primaryPurple),
              ),
            );
          }
          final isPersisted = futureSnapshot.data ?? false;
          return StreamBuilder<User?>(
            stream: authService.authStateChanges,
            initialData: isPersisted ? User(uid: 'zenith_operator_01') : null,
            builder: (context, snapshot) {
              final user = snapshot.data;
              if (user != null) {
                return const DashboardScreen();
              }
              return const OnboardingScreen();
            },
          );
        },
      ),
    );
  }
}
