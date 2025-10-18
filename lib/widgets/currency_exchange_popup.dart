import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constants.dart';
import '../models/exchange_rate.dart';

// URL de la API del Banco Central de Venezuela (simulada o real)
const String kExchangeRateApiUrl = 'https://bcvapi.tech/api/v1/dolar';

class CurrencyExchangePopup extends StatefulWidget {
  // Callback para cerrar el modal
  final VoidCallback onClose;

  const CurrencyExchangePopup({super.key, required this.onClose});

  @override
  State<CurrencyExchangePopup> createState() => _CurrencyExchangePopupState();
}

class _CurrencyExchangePopupState extends State<CurrencyExchangePopup> {
  ExchangeRate? _rate;
  bool _isLoading = true;
  String _errorMessage = '';
  // true = USD (arriba) -> BSF (abajo); false = BSF (arriba) -> USD (abajo)
  bool _isUSDtoBSF = true;
  TextEditingController _inputController = TextEditingController();
  String _outputValue = '0.00';

  @override
  void initState() {
    super.initState();
    _fetchExchangeRate();
    _inputController.addListener(_calculateConversion);
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  // Lógica para obtener la tasa de cambio
  Future<void> _fetchExchangeRate() async {
    try {
      final response = await http.get(Uri.parse(kExchangeRateApiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _rate = ExchangeRate.fromJson(data);
          _isLoading = false;
          _errorMessage = '';
          _calculateConversion(); // Recalcula la conversión con la nueva tasa
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar la tasa: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión: $e';
        _isLoading = false;
      });
    }
  }

  // Lógica de cálculo de conversión
  void _calculateConversion() {
    final inputValue = double.tryParse(_inputController.text);
    if (inputValue == null || _rate == null || inputValue < 0) {
      setState(() {
        _outputValue = '0.00';
      });
      return;
    }

    double result;
    if (_isUSDtoBSF) {
      // USD a BSF: Input * Tasa
      result = inputValue * _rate!.tasa;
    } else {
      // BSF a USD: Input / Tasa
      result = inputValue / _rate!.tasa;
    }

    setState(() {
      _outputValue = result.toStringAsFixed(2);
    });
  }

  // Función para invertir la dirección de la conversión
  void _swapCurrencies() {
    setState(() {
      _isUSDtoBSF = !_isUSDtoBSF;
      // Recalcula la conversión después del swap
      _calculateConversion();
    });
  }

  // Componente para el campo de entrada/salida de la moneda
  Widget _buildCurrencyField({required bool isTopField, required String currency}) {
    // Top field is always the input field, bottom field is always the output field
    final isEditable = isTopField;
    final value = isTopField ? _inputController.text : _outputValue;
    final hint = isTopField ? 'Ingrese monto' : 'Monto convertido';

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 1.5),
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: Alignment.center,
      child: isEditable
          ? TextField(
        controller: _inputController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: Colors.white, fontSize: 18, fontFamily: kFontFamily),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54, fontFamily: kFontFamily),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(bottom: 12),
        ),
      )
          : Text(
        '$currency $value',
        style: const TextStyle(
            color: Colors.white, fontSize: 18, fontFamily: kFontFamily),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definir las etiquetas de moneda según la dirección
    final topCurrency = _isUSDtoBSF ? 'USD \$' : 'BSF';
    final bottomCurrency = _isUSDtoBSF ? 'BSF' : 'USD \$';
    final rateLabel = _isUSDtoBSF ? '1 USD = ' : '1 BSF = ';
    final rateValue = _rate?.tasa.toStringAsFixed(2) ?? '...';
    final rateUnit = _isUSDtoBSF ? ' BSF' : ' USD';

    return Center(
      child: Material(
        color: Colors.transparent, // Asegura que solo el Container tenga color
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kBackgroundColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // Título y botón de cerrar
              Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Conversión',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: kFontFamily,
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: widget.onClose,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Campo de MONEDA SUPERIOR (siempre Input)
              _buildCurrencyField(isTopField: true, currency: topCurrency),
              const SizedBox(height: 10),

              // Icono de Swap
              IconButton(
                icon: Icon(
                  _isUSDtoBSF ? Icons.arrow_downward : Icons.arrow_upward,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: _swapCurrencies,
              ),

              // Campo de MONEDA INFERIOR (siempre Output)
              _buildCurrencyField(isTopField: false, currency: bottomCurrency),
              const SizedBox(height: 25),

              // Tasa Actual
              const Text(
                'Tasa',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: kFontFamily,
                ),
              ),
              const SizedBox(height: 10),

              // Tasa del BCV
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1.5),
                  borderRadius: BorderRadius.circular(5),
                  color: Colors.transparent,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _errorMessage.isNotEmpty
                    ? Text(
                  'Error: $_errorMessage',
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                )
                    : Text(
                  '1 USD = ${_rate?.tasa.toStringAsFixed(2) ?? '...'} BSF',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontFamily: kFontFamily,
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