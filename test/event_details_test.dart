import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summer_camp/providers/language_provider.dart';
import 'package:summer_camp/screens/event_details_screen.dart';
import 'package:summer_camp/screens/home_screen.dart';

void main() {
  testWidgets(
    'HomeScreen shows Event Details above Register Child and opens EventDetailsScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      final langProvider = LanguageProvider();
      await langProvider.setLanguage('en');

      await tester.pumpWidget(
        ChangeNotifierProvider<LanguageProvider>.value(
          value: langProvider,
          child: const MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1300));

      final eventDetailsFinder = find.text('Event Details');
      final registerChildFinder = find.text('Register Child');

      expect(find.textContaining('Banner Image Missing'), findsNothing);
      expect(eventDetailsFinder, findsOneWidget);
      expect(registerChildFinder, findsOneWidget);

      // Verify Event Details appears above Register Child.
      expect(
        tester.getTopLeft(eventDetailsFinder).dy,
        lessThan(tester.getTopLeft(registerChildFinder).dy),
      );

      await tester.ensureVisible(eventDetailsFinder);
      await tester.tap(eventDetailsFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.byType(EventDetailsScreen), findsOneWidget);
      expect(find.text('25th December 2026'), findsOneWidget);
      expect(find.text('11:00 AM onwards'), findsOneWidget);
      expect(
        find.text('Sant Nirankari Satsang Bhawan, Shalimar Bagh, Delhi'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Children of friends & relatives are also warmly welcome to participate!',
        ),
        findsOneWidget,
      );
      expect(find.text('Writing'), findsOneWidget);
      expect(find.text('Colouring'), findsOneWidget);
      expect(find.text('Drawing'), findsOneWidget);
      expect(find.text('Yoga'), findsOneWidget);
      expect(find.text('Antakshari'), findsOneWidget);
      expect(find.text('Games'), findsOneWidget);
    },
  );
}
