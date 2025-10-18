// lib/widgets/app_buttons_widget.dart
import 'package:flutter/material.dart';
import '../constants.dart';

/// AppButtons Utility Class
/// 
/// A collection of reusable button styles and builders for the application.
/// Provides consistent button design across the entire app with predefined
/// styles for different use cases (header buttons, floating action buttons).
/// 
/// Benefits:
/// • Consistent visual design throughout the app

class AppButtons {
  /// Builds a small header button for toolbars and navigation
  /// Typically used in top bars for actions like settings, help, etc.
  /// 
  /// Parameters:
  /// • icon: The icon to display
  /// • onTap: Callback function when button is pressed
  static Widget buildHeaderButton(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0),
      child: Container(
        decoration: BoxDecoration(
          color: kButtonColor, // Consistent with app theme
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: Colors.transparent, // Allows ripple effect to show through
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a prominent floating button with icon and text
  /// Used for primary actions like "Add Activity", "Calculate", etc.
  /// 
  /// Parameters:
  /// • icon: The icon to display
  /// • text: The button label text
  /// • color: The background color of the button
  /// • onTap: Callback function when button is pressed
  static Widget buildFloatingButton(IconData icon, String text, Color color, VoidCallback onTap) {
    return Flexible(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: FittedBox(
          fit: BoxFit.scaleDown, // Ensures text fits within button
          child: Text(
            text,
            style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 14),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Colors.white, width: 1.5), // White border for contrast
          ),
          minimumSize: const Size(0, 50), // Consistent button height
        ),
      ),
    );
  }
}