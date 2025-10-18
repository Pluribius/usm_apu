import 'dart:convert';

// Clase para deserializar la respuesta de la API.
class ExchangeRate {
  final double tasa;
  final DateTime fecha;

  ExchangeRate({required this.tasa, required this.fecha});

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    return ExchangeRate(
      tasa: json['tasa'].toDouble(),
      fecha: DateTime.parse(json['fecha']),
    );
  }
}
