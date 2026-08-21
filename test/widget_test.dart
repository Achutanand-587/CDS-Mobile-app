import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/main.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/secure_db_service.dart';
import 'package:mobile_app/services/ble_service.dart';
import 'package:mobile_app/services/api_sync_service.dart';
import 'package:mobile_app/services/telemetry_service.dart';
import 'package:mobile_app/services/sos_service.dart';
import 'package:mobile_app/services/member_service.dart';
import 'package:mobile_app/services/subscription_service.dart';
import 'package:mobile_app/ui/dashboard_screen.dart';
import 'package:mobile_app/ui/components/sos_card.dart';

void main() {
  testWidgets('Smoke test - App starts up with loading indicator', (WidgetTester tester) async {
    final secureDb = SecureDbService();
    final auth = AuthService();
    final apiSync = ApiSyncService();
    final ble = BleService(apiSync, secureDb);
    final telemetry = TelemetryService(startSimulation: false);
    final sos = SosService(bleService: ble, telemetryService: telemetry);
    final member = MemberService(secureDb, autoLoad: false);
    final sub = SubscriptionService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<SecureDbService>.value(value: secureDb),
          Provider<BleService>.value(value: ble),
          Provider<ApiSyncService>.value(value: apiSync),
          ChangeNotifierProvider<TelemetryService>.value(value: telemetry),
          ChangeNotifierProvider<SosService>.value(value: sos),
          ChangeNotifierProvider<MemberService>.value(value: member),
          ChangeNotifierProvider<SubscriptionService>.value(value: sub),
        ],
        child: const CDSApp(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    telemetry.dispose();
  });

  testWidgets('Dashboard UI renders Header, Telemetry Pills, SOS Card, and Resources',
      (WidgetTester tester) async {
    final secureDb = SecureDbService();
    final auth = AuthService();
    final apiSync = ApiSyncService();
    final ble = BleService(apiSync, secureDb);
    final telemetry = TelemetryService(startSimulation: false);
    final sos = SosService(bleService: ble, telemetryService: telemetry);
    final member = MemberService(secureDb, autoLoad: false);
    final sub = SubscriptionService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<SecureDbService>.value(value: secureDb),
          Provider<BleService>.value(value: ble),
          Provider<ApiSyncService>.value(value: apiSync),
          ChangeNotifierProvider<TelemetryService>.value(value: telemetry),
          ChangeNotifierProvider<SosService>.value(value: sos),
          ChangeNotifierProvider<MemberService>.value(value: member),
          ChangeNotifierProvider<SubscriptionService>.value(value: sub),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify Header ZENITH
    expect(find.text('ZENITH'), findsOneWidget);

    // Verify Telemetry Pills
    expect(find.text('SPEED'), findsOneWidget);
    expect(find.text('G-FORCE'), findsOneWidget);
    expect(find.text('NETWORK'), findsOneWidget);

    // Verify Dashboard Title & SOS Card
    expect(find.text('Your Dashboard'), findsOneWidget);
    expect(find.text('Hold SOS'), findsOneWidget);

    // Verify Resources Grid
    expect(find.text('Your Resources'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);
    expect(find.text('Bluetooth'), findsOneWidget);
    expect(find.text('Active Members'), findsOneWidget);
    expect(find.text('Medical Details'), findsOneWidget);
    expect(find.text('Pass Members'), findsOneWidget);
    expect(find.text('Add Members'), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);

    telemetry.dispose();
  });

  testWidgets('SOS Emergency triggers dynamic transition from Purple to RED state',
      (WidgetTester tester) async {
    final secureDb = SecureDbService();
    final auth = AuthService();
    final apiSync = ApiSyncService();
    final ble = BleService(apiSync, secureDb);
    final telemetry = TelemetryService(startSimulation: false);
    final sos = SosService(bleService: ble, telemetryService: telemetry);
    final member = MemberService(secureDb, autoLoad: false);
    final sub = SubscriptionService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<SecureDbService>.value(value: secureDb),
          Provider<BleService>.value(value: ble),
          Provider<ApiSyncService>.value(value: apiSync),
          ChangeNotifierProvider<TelemetryService>.value(value: telemetry),
          ChangeNotifierProvider<SosService>.value(value: sos),
          ChangeNotifierProvider<MemberService>.value(value: member),
          ChangeNotifierProvider<SubscriptionService>.value(value: sub),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SosCard()),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Initially in normal Purple "Hold SOS" state
    expect(find.text('Hold SOS'), findsOneWidget);
    expect(sos.isSosActive, false);

    // Trigger SOS Emergency
    sos.triggerSos();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // State is now Active and shows emergency broadcasting
    expect(sos.isSosActive, true);
    expect(find.text('SOS ACTIVE'), findsOneWidget);
    expect(find.text('EMERGENCY BROADCASTING'), findsOneWidget);
    expect(find.text('RESOLVE EMERGENCY / CANCEL'), findsOneWidget);

    // Resolve SOS Emergency
    sos.resolveSos();
    await tester.pump(const Duration(milliseconds: 700));

    expect(sos.isSosActive, false);
    expect(find.text('Hold SOS'), findsOneWidget);

    telemetry.dispose();
  });
}
