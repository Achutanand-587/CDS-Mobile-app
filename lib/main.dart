import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/auth_service.dart';
import 'services/secure_db_service.dart';
import 'services/ble_service.dart';
import 'services/api_sync_service.dart';
import 'ui/onboarding_screen.dart';
import 'ui/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final secureDbService = SecureDbService();
  await secureDbService.initDb();

  final authService = AuthService();
  final apiSyncService = ApiSyncService();
  final bleService = BleService(apiSyncService, secureDbService);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<SecureDbService>.value(value: secureDbService),
        Provider<BleService>.value(value: bleService),
        Provider<ApiSyncService>.value(value: apiSyncService),
      ],
      child: const CDSApp(),
    ),
  );
}

class CDSApp extends StatelessWidget {
  const CDSApp({Key? key}) : super(key: key);

  static const Color background = Color(0xFF10131A);
  static const Color primaryCyan = Color(0xFF00F0FF);
  static const Color secondaryRed = Color(0xFFC5020B);

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return MaterialApp(
      title: 'Zenith Vehicle Lifeline',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        primaryColor: primaryCyan,
        colorScheme: const ColorScheme.dark(
          primary: primaryCyan,
          secondary: secondaryRed,
          surface: Color(0xFF191C22),
          background: background,
        ),
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0E14),
          elevation: 0,
        ),
      ),
      home: FutureBuilder<bool>(
        future: authService.isPermanentlyLoggedIn(),
        builder: (context, futureSnapshot) {
          if (futureSnapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: background,
              body: Center(child: CircularProgressIndicator(color: primaryCyan)),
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
