// BizCard Cloud: business cards saved in Cloud Firestore (Firebase).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'form_screen.dart';

Future<void> main() async {
  // 1. Flutter must be ready before we talk to Firebase.
  WidgetsFlutterBinding.ensureInitialized();
  // 2. Connect the app to OUR Firebase project.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BizCardApp());
}

class BizCardApp extends StatelessWidget {
  const BizCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'כרטיס ביקור',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      // Every screen and every dialog: right to left.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const FormScreen(),
    );
  }
}
