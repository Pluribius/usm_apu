// lib/widgets/activity_header_widget.dart
import 'package:flutter/material.dart';
import '../constants.dart';

class ActivityHeaderWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController numberController;
  final TextEditingController performanceController;
  final TextEditingController unitController;

  const ActivityHeaderWidget({
    super.key,
    required this.nameController,
    required this.numberController,
    required this.performanceController,
    required this.unitController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabeledTextField('Nombre', nameController),
        _buildLabeledTextField('Numerio de Partida', numberController),
        _buildLabeledTextField('Rendimiento', performanceController),
        _buildLabeledTextField('Unidad', unitController),
      ],
    );
  }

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
            readOnly: isReadOnly,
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