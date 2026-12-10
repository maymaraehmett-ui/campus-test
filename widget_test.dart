import 'package:campus/app.dart';
import 'package:campus/screens/auth/login_screen.dart';
import 'package:campus/screens/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows setup instructions when Firebase is not configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CampusApp(startupError: 'Run flutterfire configure'),
    );

    expect(find.text('Connect your Firebase project'), findsOneWidget);
    expect(find.text('Run flutterfire configure'), findsOneWidget);
  });

  testWidgets('login form validates email and password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('registration form validates required student details', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    await tester.ensureVisible(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your student ID'), findsOneWidget);
    expect(find.text('Select your department'), findsOneWidget);
    expect(find.text('Select your academic year'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsNothing);
  });
}
