import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:survey_person_login_page/screens/login_screen.dart';
import 'package:survey_person_login_page/constants/colors.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    testWidgets('LoginScreen displays app name and login form', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      // Check if app name is displayed
      expect(find.text('V Survey'), findsOneWidget);
      
      // Check if welcome text is displayed
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign in to access your surveys'), findsOneWidget);

      // Check if email and password fields are present
      expect(find.byType(TextField), findsNWidgets(2));
      
      // Check if sign in button is present
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('Email field validation works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      // Find the sign in button and tap it without entering email
      final signInButton = find.text('Sign In');
      await tester.tap(signInButton);
      await tester.pump();

      // Should show email validation error
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('Password field validation works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      // Enter valid email but no password
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@example.com');

      // Tap sign in button
      final signInButton = find.text('Sign In');
      await tester.tap(signInButton);
      await tester.pump();

      // Should show password validation error
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('Invalid email format shows validation error', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      // Enter invalid email format
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'invalid-email');

      // Tap sign in button
      final signInButton = find.text('Sign In');
      await tester.tap(signInButton);
      await tester.pump();

      // Should show email format validation error
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('Short password shows validation error', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      // Enter valid email and short password
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.first, 'test@example.com');
      await tester.enterText(textFields.last, '123');

      // Tap sign in button
      final signInButton = find.text('Sign In');
      await tester.tap(signInButton);
      await tester.pump();

      // Should show password length validation error
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });
  });
}