import 'package:flutter/material.dart';
import '../widgets/top_button_bar.dart';
import '../widgets/investment_chart_frame.dart';
import '../widgets/activity_list_frame.dart';
import '../widgets/activity_duration_calculator.dart';
import '../widgets/currency_exchange_popup.dart';
import '../constants.dart';
import '../models/activity_model.dart'; // Add this import

/// HomeScreen - Main Application Screen
/// 
/// The primary screen of the APU (Activity Unit Price) calculation application.
/// Serves as the dashboard showing investment charts, activity lists, and
/// providing access to all main features of the application.
/// 
/// Screen Layout:
/// 1. Top Button Bar - Navigation and utility buttons
/// 2. Investment Chart - Visual representation of investment data
/// 3. Activity List - Management of construction activities and calculations
/// 
/// Features:
/// • Currency exchange rate management
/// • Investment progress tracking
/// • Activity creation and management
/// • Real-time data updates
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Activity> _activities = []; // List of all created activities

  /// Shows the currency exchange rate popup for financial calculations
  void _showCurrencyExchangePopup() {
    showDialog(
      context: context,
      barrierDismissible: true, // Allows closing by tapping outside
      builder: (BuildContext context) {
        return CurrencyExchangePopup(
          onClose: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  /// Adds a new activity to the activities list
  /// Called when a new activity is created in the ActivityListFrame
  void _addActivity(Activity activity) {
    setState(() {
      _activities.add(activity);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor, // Consistent app background
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              // Top Button Bar - Navigation and utilities
              TopButtonBar(
                onCurrencyTap: _showCurrencyExchangePopup,
              ),

              // Investment Chart Frame - Visual data representation
              const InvestmentChartFrame(),

              // Activity List Frame - Activity management and calculations
              ActivityListFrame(
                onActivityAdded: _addActivity,
                activities: _activities,
              ),
            ],
          ),
        ),
      ),
    );
  }
}