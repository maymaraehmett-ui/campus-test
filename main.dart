import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? startupError;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on StateError catch (error) {
    startupError = error.message;
  } on FirebaseException catch (error) {
    startupError = 'Firebase could not start: ${error.message ?? error.code}';
  }

  runApp(CampusApp(startupError: startupError));
}
