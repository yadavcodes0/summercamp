import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/language_provider.dart';
import 'package:summer_camp/widgets/entry_pass_card.dart';

void main() {
  testWidgets('EntryPassCard renders full entry pass details and QR code', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final langProvider = LanguageProvider();
    await langProvider.setLanguage('en');

    final child = ChildModel(
      id: 'uuid-1',
      childId: 'KW2026-0001',
      childName: 'Aarav Sharma',
      age: 9,
      parentName: 'Rajesh Sharma',
      phone: '9876543210',
      address: 'Delhi',
      gender: 'Male',
      branchName: 'Shalimar Bagh',
      entryStatus: false,
      createdAt: DateTime(2026, 12, 10),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<LanguageProvider>.value(
        value: langProvider,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 400,
                  child: EntryPassCard(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('ENTRY PASS'), findsOneWidget);
    expect(find.text('Kids Workshop 2026'), findsOneWidget);
    expect(
      find.text('Sant Nirankari Satsang Bhawan, Shalimar Bagh'),
      findsOneWidget,
    );
    expect(find.text('25 Dec 2026 • 11:00 AM onwards'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('9 years'), findsOneWidget);
    expect(find.text('Shalimar Bagh'), findsOneWidget);
    expect(find.text('Rajesh Sharma'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('KW2026-0001'), findsNWidgets(2));
    expect(find.byType(QrImageView), findsOneWidget);
  });
}
