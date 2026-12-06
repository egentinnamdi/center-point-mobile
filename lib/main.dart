import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (err) {
    debugPrint('[Firebase] Initialization skipped: $err');
  }
  runApp(const CenterPointApp(useLiveBackend: true));
}
