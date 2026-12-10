import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'arna_mini.dart';
import 'firebase_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  String? firebaseError;
  try {
    await Firebase.initializeApp(options: FirebaseSettings.options);
    firebaseReady = true;
  } catch (error) {
    firebaseError = error.toString();
  }
  runApp(ArnaMini(firebaseReady: firebaseReady, firebaseError: firebaseError));
}
