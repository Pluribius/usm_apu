// lib/models/activity_model.dart
class Activity {
  final String name;
  final String number;
  final String performance;
  final String unit;
  final double materialesTotal;
  final double equiposTotal;
  final double obrerosTotal;
  final double prestaciones;
  final double bono;
  final double manoDeObra;
  final double unitarioManoDeObra;
  final double unitarioMaterial;
  final double unitarioEquipo;
  final double subtotal;
  final double administracion;
  final double utilidad;
  final double apu;
  final DateTime createdAt;
  
  // New fields for activity duration calculator
  final double quantity;
  final double workers;
  final double dailyHours;
  final double duration;

  Activity({
    required this.name,
    required this.number,
    required this.performance,
    required this.unit,
    required this.materialesTotal,
    required this.equiposTotal,
    required this.obrerosTotal,
    required this.prestaciones,
    required this.bono,
    required this.manoDeObra,
    required this.unitarioManoDeObra,
    required this.unitarioMaterial,
    required this.unitarioEquipo,
    required this.subtotal,
    required this.administracion,
    required this.utilidad,
    required this.apu,
    required this.createdAt,
    // Initialize new fields with default values to maintain backward compatibility
    this.quantity = 0.0,
    this.workers = 0.0,
    this.dailyHours = 0.0,
    this.duration = 0.0,
  });
}