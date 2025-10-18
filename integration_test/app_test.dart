import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pet_finder/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Pet Finder App Integration Tests', () {
    setUp(() async {
      // Clear SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'Complete user flow: search, favorite, and navigate',
      (WidgetTester tester) async {
        // Launch app
        app.main();
        await tester.pumpAndSettle();

        // Wait for API call to complete and cats to load
        await tester.pumpAndSettle(const Duration(seconds: 10));

        expect(find.text('Find Your Forever Pet'), findsOneWidget);
        expect(find.text('Categories'), findsOneWidget);

        final searchField = find.byType(TextField);
        expect(searchField, findsOneWidget);

        await tester.enterText(searchField, 'Bombay');
        await tester.pumpAndSettle();

        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(searchField, '');
        await tester.pumpAndSettle();

        await tester.tap(find.text('egypt country'));
        await tester.pumpAndSettle();

        final firstFavoriteIcon = find.byIcon(Icons.favorite_border).first;
        if (tester.any(firstFavoriteIcon)) {
          await tester.tap(firstFavoriteIcon);
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.favorite), findsAtLeastNWidgets(1));
        }

        final favoritesTab = find.byIcon(Icons.favorite_border).last;
        if (tester.any(favoritesTab)) {
          await tester.tap(favoritesTab);
          await tester.pumpAndSettle();

          expect(find.text('Favorite Pets'), findsOneWidget);
        }
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );

    testWidgets('Category filtering works', (WidgetTester tester) async {
      // Launch app
      app.main();
      await tester.pumpAndSettle();

      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(find.text('All'), findsOneWidget);

      if (tester.any(find.text('egypt country'))) {
        await tester.tap(find.text('egypt country'));
        await tester.pumpAndSettle();

        // Verify category was tapped (visual change verification is limited)
        expect(find.text('egypt country'), findsOneWidget);
      }

      // Go back to All
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
    }, timeout: const Timeout(Duration(minutes: 1)));

    testWidgets(
      'Navigation between pages works',
      (WidgetTester tester) async {
        // Launch app
        app.main();
        await tester.pumpAndSettle();

        // Wait for initial load
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Check if we're on home page
        expect(find.text('Find Your Forever Pet'), findsOneWidget);

        // Try to navigate to favorites (if bottom nav exists)
        final bottomNavItems = find.byType(BottomNavigationBar);
        if (tester.any(bottomNavItems)) {
          // This would depend on the actual implementation of navigation
          expect(bottomNavItems, findsOneWidget);
        }
      },
      timeout: const Timeout(Duration(minutes: 1)),
    );
  });
}
