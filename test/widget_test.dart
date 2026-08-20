// Basic Flutter widget test for CDSApp startup.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/main.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/secure_db_service.dart';
import 'package:mobile_app/services/ble_service.dart';
import 'package:mobile_app/services/api_sync_service.dart';

void main() {
  testWidgets('Smoke test - App starts up', (WidgetTester tester) async {
    final secureDb = SecureDbService();
    final auth = AuthService();
    final apiSync = ApiSyncService();
    final ble = BleService(apiSync, secureDb);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<SecureDbService>.value(value: secureDb),
          Provider<BleService>.value(value: ble),
          Provider<ApiSyncService>.value(value: apiSync),
        ],
        child: const CDSApp(),
      ),
    );

    // Verify initial screen loading spinner is present
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
