import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // replace with generated file or leave placeholder
import 'screens/home_screen.dart';
import 'db/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase if options available (try-catch to allow running without config)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase options not provided yet. App will still run for UI preview.
    print('Firebase not initialized: $e');
  }

  // init DB and seed dummy data if first run
  await DBHelper.instance.init();
  final prefs = await SharedPreferences.getInstance();
  final seeded = prefs.getBool('seeded_v1') ?? false;
  if (!seeded) {
    await DBHelper.instance.seedDemoData();
    await prefs.setBool('seeded_v1', true);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Board',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
