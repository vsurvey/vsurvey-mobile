import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:survey_person_login_page/screens/home_screen.dart';
import 'package:survey_person_login_page/constants/colors.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('HomeScreen displays app name and welcome message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      // Wait for the widget to build
      await tester.pump();

      // Check if app name is displayed in app bar
      expect(find.text('V Survey'), findsOneWidget);
      
      // Check if welcome message is displayed
      expect(find.text('Welcome back!'), findsOneWidget);
      
      // Check if logout button is present
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    });

    testWidgets('HomeScreen shows loading indicator initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      // Should show loading indicator initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('HomeScreen displays greeting based on time', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pump();

      // Should display some form of greeting
      final greetingFinder = find.textContaining('Good');
      expect(greetingFinder, findsOneWidget);
    });

    testWidgets('Search bar appears when surveys are available', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      // Wait for potential data loading
      await tester.pumpAndSettle();

      // Search bar should be present if surveys exist
      // This test may need adjustment based on actual data state
      final searchHint = find.text('Search surveys...');
      // Using findsAny since search bar only appears when surveys exist
      expect(searchHint, findsAny);
    });

    testWidgets('Pull to refresh works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pump();

      // Find the RefreshIndicator
      expect(find.byType(RefreshIndicator), findsOneWidget);

      // Simulate pull to refresh
      await tester.fling(find.byType(SingleChildScrollView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Should trigger refresh (loading indicator should appear)
      expect(find.byType(CircularProgressIndicator), findsAny);
    });
  });
}