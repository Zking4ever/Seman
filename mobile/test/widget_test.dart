import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app/app.dart';
import 'package:mobile/core/services/backend_alert_client.dart';

void main() {
  testWidgets('SEMAN app renders all 3 tabs and core interactions', (
    WidgetTester tester,
  ) async {
    addTearDown(() {
      BackendAlertClient.instance.stopPolling();
    });

    await tester.pumpWidget(const ProviderScope(child: SemanApp()));
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Map screen (initial route)
    // Header renders only the logo on the top-left
    expect(find.byType(Image), findsWidgets);
    expect(find.text('To Central Station'), findsOneWidget);
    expect(find.text('94% Safe Corridor • 28 min'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);

    // 3-tab bottom navigation bar
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Config'), findsOneWidget);

    // 2. Switch to Report tab
    await tester.tap(find.text('Report'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('4th St & Oak Ave • Current Location'), findsOneWidget);
    expect(find.text('Safe'), findsOneWidget);
    expect(find.text('Caution'), findsOneWidget);
    expect(find.text('Unsafe'), findsOneWidget);
    expect(find.text('Poor Lighting'), findsOneWidget);
    expect(find.text('0/200'), findsOneWidget);

    // Select Safe status and submit
    await tester.tap(find.text('Safe'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Marked as Safe'), findsOneWidget);

    final submitFinder = find.text('Submit Safety Report');
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Report Submitted • Thank You'), findsOneWidget);

    // Advance past the 2.4s reset timer cleanly
    await tester.pump(const Duration(milliseconds: 2500));

    // 3. Switch to Config tab
    await tester.tap(find.text('Config'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Emergency Contacts'), findsOneWidget);
    expect(find.text('Mom'), findsOneWidget);
    expect(find.text('Mark (Brother)'), findsOneWidget);
    expect(find.text('SOS Message Template'), findsOneWidget);
    expect(find.text('+ Map Link'), findsOneWidget);
    expect(find.text('Backend Server URL'), findsOneWidget);

    // Inject + Map Link token and verify live preview updates
    final mapLinkChip = find.text('+ Map Link');
    await tester.ensureVisible(mapLinkChip);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(mapLinkChip);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.textContaining('https://seman.live/loc/8492'),
      findsOneWidget,
    );

    // Save configuration
    final saveConfigBtn = find.text('Save Configuration');
    await tester.ensureVisible(saveConfigBtn);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(saveConfigBtn);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Saving Encrypted SOS Beacon...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Configuration Saved & Active!'), findsOneWidget);

    BackendAlertClient.instance.stopPolling();
  });
}
