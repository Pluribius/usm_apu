import 'package:flutter/material.dart';
import '../constants.dart';

class TopButtonBar extends StatelessWidget {
  // 1. Añadir callback para el botón de divisas
  final VoidCallback onCurrencyTap;

  const TopButtonBar({super.key, required this.onCurrencyTap}); // 2. Actualizar constructor

  // Helper function to build a button
  Widget _buildButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: kButtonColor, // Use the defined button color
        borderRadius: BorderRadius.circular(10), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 3), // Bottom shadow
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          // Logo placeholder
          Image.asset(
            kLogoPath, // Use the constant path
            height: 90,
            width: 90,
            fit: BoxFit.contain,
          ),

          // Buttons (Ahora con onTap)
          Row(
            spacing: 15,
            children: <Widget>[
              // Botón 1: Cambio de divisas (USD/BSF)
              _buildButton(Icons.monetization_on, onCurrencyTap), // Usar el nuevo callback

              // Botón 2: Imprimir/Exportar
              _buildButton(Icons.print, () => print('Print button pressed')),

              // Botón 3: Configuración/Ajustes
              _buildButton(Icons.settings, () => print('Settings button pressed')),

              // Botón 4: Editar/Notas
              _buildButton(Icons.file_present, () => print('Edit button pressed')),
            ],
          ),
        ],
      ),
    );
  }
}
