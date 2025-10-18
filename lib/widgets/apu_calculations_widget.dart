// lib/widgets/apu_calculations_widget.dart
import 'package:flutter/material.dart';
import '../constants.dart';

/// APUCalculationsWidget Widget
/// 
/// Displays the final calculation results for Activity Unit Price (APU)
/// including labor costs, material costs, equipment costs, and final pricing.
/// 
/// This widget shows read-only calculated values that are computed based on
/// user inputs in other parts of the application. It provides a clear breakdown
/// of how the final APU is calculated.
/// 
/// Calculation Flow:
/// 1. Labor Costs (with benefits and bonuses)
/// 2. Unit Material Costs
/// 3. Unit Equipment Costs
/// 4. Subtotal (sum of above)
/// 5. Administration (15%)
/// 6. Profit/Contingencies (10%)
/// 7. Final APU (total of all components)
class APUCalculationsWidget extends StatelessWidget {
  // Controllers for displaying calculated values (read-only)
  final TextEditingController prestacionesController;      // Benefits (400%)
  final TextEditingController bonoController;              // Bonus amount
  final TextEditingController manoDeObraController;        // Total labor cost
  final TextEditingController unitarioManoDeObraController; // Unit labor cost
  final TextEditingController unitarioMaterialController;  // Unit material cost
  final TextEditingController unitarioEquipoController;    // Unit equipment cost
  final TextEditingController subtotalController;          // Subtotal before margins
  final TextEditingController administracionController;    // 15% administration
  final TextEditingController utilidadController;          // 10% profit/contingencies
  final TextEditingController apuController;               // Final Activity Unit Price

  const APUCalculationsWidget({
    super.key,
    required this.prestacionesController,
    required this.bonoController,
    required this.manoDeObraController,
    required this.unitarioManoDeObraController,
    required this.unitarioMaterialController,
    required this.unitarioEquipoController,
    required this.subtotalController,
    required this.administracionController,
    required this.utilidadController,
    required this.apuController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: kButtonColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Widget Title
              const Text(
                'APU Calculations',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // Labor Calculations Section
              const Text(
                'Labor:',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildLabeledTextField('Benefits (400%)', prestacionesController, isReadOnly: true),
              _buildLabeledTextField('Bonus', bonoController),
              _buildLabeledTextField('Total Labor', manoDeObraController, isReadOnly: true),
              _buildLabeledTextField('Unit Labor Cost', unitarioManoDeObraController, isReadOnly: true),

              // Final Calculations Section
              const SizedBox(height: 10),
              const Text(
                'Final Calculations:',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildLabeledTextField('Subtotal', subtotalController, isReadOnly: true),
              _buildLabeledTextField('15% Administration', administracionController, isReadOnly: true),
              _buildLabeledTextField('10% Profit/Contingencies', utilidadController, isReadOnly: true),
              _buildLabeledTextField('APU', apuController, isReadOnly: true),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a labeled text field for displaying calculated values
  /// Most fields are read-only since they display calculated results
  Widget _buildLabeledTextField(String label, TextEditingController controller, {bool isReadOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(5),
            color: kBackgroundColor.withOpacity(0.8),
          ),
          child: TextField(
            controller: controller,
            readOnly: isReadOnly, // Most fields are read-only calculated values
            style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              isDense: true,
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}