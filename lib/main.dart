import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // Import the initial screen
import '../constants.dart'; // Import shared constants from lib/constants.dart
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'USM APU',
      // The theme colors are mostly overridden in the dark custom background,
      // so we keep MaterialApp simple.
      debugShowCheckedModeBanner: false, // <-- REMOVED DEBUG RIBBON
      home: SplashScreen(), // Starts the app on the splash screen
    );
  }
}
