import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:survey_person_login_page/screens/home_screen.dart';
import 'package:survey_person_login_page/constants/colors.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('HomeScreen displays app name and logout button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      // Wait for the widget to build
      await tester.pump();

      // Check if app name is displayed in app bar
      expect(find.text('V Survey'), findsOneWidget);
      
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

    testWidgets('HomeScreen shows loading initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      // Should show loading indicator initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('HomeScreen has RefreshIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pump();

      // Check if RefreshIndicator is present
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('HomeScreen displays app bar correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pump();

      // Check if app bar is present
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('V Survey'), findsOneWidget);
    });
  });
}