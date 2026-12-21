import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_layout.dart';

void main() {
  testWidgets('AdminLayout renders paused state and navigates all live tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = AdminDashboardProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminDashboardProvider>.value(
        value: provider,
        child: const MaterialApp(home: AdminLayout()),
      ),
    );
    await tester.pump();

    expect(find.text('Kids Workshop Live Console'), findsOneWidget);
    expect(find.text('Go Live Now'), findsOneWidget);

    // Seed live test data
    provider.setTestData(
      children: [
        ChildModel(
          id: '1',
          childId: 'KW2026-0001',
          childName: 'Aarav Sharma',
          age: 8,
          parentName: 'Rajesh Sharma',
          phone: '9876543210',
          address: 'Delhi',
          gender: 'Male',
          branchName: 'Shalimar Bagh',
          entryStatus: true,
          entryTime: DateTime(2026, 12, 25, 11, 15),
          markedByVolunteerName: 'Ragini Chhabra',
          markedByVolunteerPhone: '9999999999',
          createdAt: DateTime.now(),
        ),
        ChildModel(
          id: '2',
          childId: 'KW2026-0002',
          childName: 'Ananya Verma',
          age: 14,
          parentName: 'Sunita Verma',
          phone: '9876543211',
          address: 'Delhi',
          gender: 'Female',
          branchName: 'Pitampura',
          entryStatus: false,
          createdAt: DateTime.now(),
        ),
      ],
      volunteers: [
        {
          'full_name': 'Ragini Chhabra',
          'age': 24,
          'gender': 'Female',
          'branch_name': 'Shalimar Bagh',
          'phone_number': '9999999999',
          'email_address': 'ragini@example.com',
          'address': 'Shalimar Bagh, Delhi',
          'is_on_duty': true,
          'last_active_at': DateTime(2026, 12, 25, 11, 15).toIso8601String(),
        },
      ],
    );
    await tester.pump();

    // Overview tab assertions
    expect(find.text('Satsang Bhawan Gate Check-In Progress'), findsOneWidget);
    expect(
      find.text(
        '1 of 2 registered children welcomed into Kids Workshop (50.0%)',
      ),
      findsOneWidget,
    );
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Export Report'), findsNothing);

    // Switch to Children tab
    await tester.tap(find.text('Children'));
    await tester.pump();
    expect(find.text('2 participants'), findsOneWidget);
    expect(find.text('Ananya Verma'), findsOneWidget);

    // Switch to Volunteers tab
    await tester.tap(find.text('Volunteers'));
    await tester.pump();
    expect(find.text('Registered Volunteers'), findsOneWidget);
    expect(find.text('Ragini Chhabra'), findsOneWidget);
    expect(find.text('On Gate'), findsOneWidget);
    expect(find.text('ragini@example.com'), findsOneWidget);

    // Switch to Analytics tab
    await tester.tap(find.text('Analytics'));
    await tester.pump();
    expect(find.text('Entry Rate'), findsOneWidget);
    expect(find.text('50.0%'), findsOneWidget);
    expect(
      find.text('Satsang Branch Registrations vs Check-Ins'),
      findsOneWidget,
    );

    // Switch to Reports tab (below Analytics in sidebar)
    final analyticsNav = find.text('Analytics').first;
    final reportsNav = find.text('Reports');
    expect(reportsNav, findsOneWidget);
    expect(
      tester.getTopLeft(reportsNav).dy,
      greaterThan(tester.getTopLeft(analyticsNav).dy),
    );

    await tester.tap(reportsNav);
    await tester.pump();
    expect(find.text('Generate & Print Custom Report'), findsOneWidget);
    expect(find.text('Print Report'), findsOneWidget);
    expect(find.text('Export Excel (.xls)'), findsOneWidget);
    expect(find.text('Export CSV (.csv)'), findsOneWidget);
    expect(find.text('Select Data to Include'), findsOneWidget);
  });

  testWidgets('AdminLayout collapses sidebar to drawer on narrow viewports', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = AdminDashboardProvider();
    provider.setTestData(children: const []);

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminDashboardProvider>.value(
        value: provider,
        child: const MaterialApp(home: AdminLayout()),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Satsang Bhawan Admin'), findsOneWidget);
  });
}
