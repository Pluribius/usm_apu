import 'package:flutter/material.dart';
import '../widgets/top_button_bar.dart';
import '../widgets/investment_chart_frame.dart';
import '../widgets/activity_list_frame.dart';
import '../widgets/activity_duration_calculator.dart';
import '../widgets/currency_exchange_popup.dart';
import '../constants.dart';
import '../models/activity_model.dart'; // Add this import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Activity> _activities = [];

  void _showCurrencyExchangePopup() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CurrencyExchangePopup(
          onClose: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  void _addActivity(Activity activity) {
    setState(() {
      _activities.add(activity);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              // Top Button Bar
              TopButtonBar(
                onCurrencyTap: _showCurrencyExchangePopup,
              ),

              // Investment Chart Frame
              const InvestmentChartFrame(),

              // Activity Duration Calculator
              ActivityDurationCalculator(activities: _activities),

              // Activity List Frame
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