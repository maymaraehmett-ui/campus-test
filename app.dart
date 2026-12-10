import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'models/student_profile.dart';
import 'screens/auth/login_screen.dart';
import 'screens/student_home_screen.dart';
import 'services/student_repository.dart';

const campusPurple = Color(0xFF6549D8);
const campusInk = Color(0xFF29243D);
const campusLavender = Color(0xFFF2EFFF);
const campusCanvas = Color(0xFFFAF9FC);

class CampusApp extends StatelessWidget {
  const CampusApp({super.key, this.startupError});

  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Student Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: campusPurple,
          primary: campusPurple,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: campusCanvas,
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: campusInk,
          displayColor: campusInk,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE7E3EF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE7E3EF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: campusPurple, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: campusPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      home: startupError == null
          ? const AuthGate()
          : FirebaseSetupScreen(message: startupError!),
    );
  }
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFFEAE6F2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      color: campusPurple,
                      size: 42,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Connect your Firebase project',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Text(message, style: const TextStyle(height: 1.55)),
                    const SizedBox(height: 20),
                    const SelectableText(
                      'dart pub global activate flutterfire_cli\n'
                      'flutterfire configure',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        height: 1.8,
                        color: campusPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enable Email/Password sign-in in Firebase Authentication '
                      'and create a Cloud Firestore database before running '
                      'the app again.',
                      style: TextStyle(height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return _LoadErrorScreen(
            message:
                'Unable to check your sign-in status: '
                '${authSnapshot.error}',
          );
        }
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final user = authSnapshot.data;
        if (user == null) return const LoginScreen();

        return StreamBuilder<StudentProfile?>(
          stream: StudentRepository().watchStudent(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.hasError) {
              return _LoadErrorScreen(
                message:
                    'Unable to load your student profile: '
                    '${profileSnapshot.error}',
              );
            }
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }
            final profile = profileSnapshot.data;
            return StudentHomeScreen(
              user: user,
              profile: profile,
              openProfileInitially: profile == null,
            );
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator(color: campusPurple)),
  );
}

class _LoadErrorScreen extends StatelessWidget {
  const _LoadErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}
