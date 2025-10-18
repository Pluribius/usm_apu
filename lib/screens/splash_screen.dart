import 'package:flutter/material.dart';
import 'dart:async'; // Required for the Timer
import '../constants.dart'; // Import shared constants from lib/constants.dart
import 'home_screen.dart';

/// SplashScreen - Application Launch Screen
/// 
/// Displays when the app first launches, showing branding information
/// and automatically navigating to the main HomeScreen after a brief delay.
/// 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    // Start a timer to navigate to the home screen after 2 seconds
    Timer(const Duration(seconds: 2), () {
      // Use pushReplacement to replace the splash screen so the user can't go back
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (context) {
              
              return const HomeScreen();
            }
        ),
      );
    });
  }

  // Helper function to create the text style (now using kFontFamily from constants file)
  TextStyle _getTextStyle({double size = 18, bool isBold = false}) {
    return TextStyle(
      fontFamily: kFontFamily,
      color: Colors.white,
      fontSize: size,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      decoration: TextDecoration.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Set the background color using kBackgroundColor
      backgroundColor: kBackgroundColor,

      // 2. Use a SafeArea to ensure content is visible below notches/status bars
      body: SafeArea(
        // 3. Center the entire content vertically and horizontally
        child: Center(
          // 4. Use a Column to stack the elements (Text, Image, Text)
          child: Column(
            // Distribute space between the elements
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              // --- TOP TEXT BLOCK ---
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    Text(
                      'Universidad Santa Maria',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: kFontFamily, // Use constant
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8), // Small vertical space
                    Text(
                      'La Florencia\nFacultad de Ingeniería\nIngeniera de Sistemas',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: kFontFamily, // Use constant
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // --- LOGO IMAGE ---
              Image.asset(
                kLogoPath, // Use constant
                width: 150,
                height: 150,
                fit: BoxFit.contain,
              ),

              // --- BOTTOM TEXT BLOCK ---
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Herramienta para\nCalculo de Precio\nUnitario',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontFamily, // Use constant
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}