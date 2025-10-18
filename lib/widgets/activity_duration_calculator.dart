// lib/widgets/activity_duration_calculator.dart
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/activity_model.dart';

class ActivityDurationCalculator extends StatefulWidget {
  final List<Activity> activities;

  const ActivityDurationCalculator({super.key, required this.activities});

  @override
  State<ActivityDurationCalculator> createState() => _ActivityDurationCalculatorState();
}

class _ActivityDurationCalculatorState extends State<ActivityDurationCalculator> {
  Activity? _selectedActivity;
  DateTime _startDate = DateTime.now();
  double _totalUnits = 0.0;
  List<WorkDay> _workDays = [];

  @override
  void initState() {
    super.initState();
    if (widget.activities.isNotEmpty) {
      _selectedActivity = widget.activities.first;
    }
  }

  void _calculateDuration() {
    if (_selectedActivity == null || _totalUnits <= 0) return;

    final performance = double.tryParse(_selectedActivity!.performance) ?? 0.0;
    if (performance <= 0) return;

    final totalDays = (_totalUnits / performance).ceil();
    _workDays = [];

    DateTime currentDate = _startDate;
    int daysAdded = 0;

    // Calculate work days (skip weekends)
    while (daysAdded < totalDays) {
      // Skip weekends (Saturday = 6, Sunday = 7)
      if (currentDate.weekday != DateTime.saturday && currentDate.weekday != DateTime.sunday) {
        _workDays.add(WorkDay(
          date: currentDate,
          dayNumber: daysAdded + 1,
          unitsCompleted: performance,
          cumulativeUnits: (daysAdded + 1) * performance,
        ));
        daysAdded++;
      }
      currentDate = currentDate.add(const Duration(days: 1));
    }

    setState(() {});
  }

  void _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: kButtonColor,
            colorScheme: ColorScheme.light(primary: kButtonColor),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
      _calculateDuration();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        decoration: BoxDecoration(
          color: kBackgroundColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: kButtonColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: const Center(
                child: Text(
                  'Calculadora de Duración',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Input Section
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  // Activity Dropdown
                  _buildDropdownField(
                    'Actividad:',
                    _selectedActivity?.name ?? 'Seleccionar Actividad',
                    () => _showActivityDropdown(),
                  ),
                  const SizedBox(height: 15),

                  // Start Date
                  _buildDateField(
                    'Fecha de Inicio:',
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    _selectStartDate,
                  ),
                  const SizedBox(height: 15),

                  // Total Units
                  _buildNumberField(
                    'Unidades Totales a Realizar:',
                    _totalUnits,
                    (value) {
                      setState(() {
                        _totalUnits = value;
                      });
                      _calculateDuration();
                    },
                  ),
                  const SizedBox(height: 15),

                  // Performance Info
                  if (_selectedActivity != null)
                    _buildInfoRow(
                      'Rendimiento:',
                      '${_selectedActivity!.performance} ${_selectedActivity!.unit}/día',
                    ),
                ],
              ),
            ),

            // Results Section
            if (_workDays.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    const Divider(color: Colors.white54),
                    const SizedBox(height: 10),
                    _buildResultsSection(),
                    const SizedBox(height: 20),
                    _buildGanttChart(),
                  ],
                ),
              )
            else if (_selectedActivity != null && _totalUnits > 0)
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'Presiona calcular para ver la duración',
                  style: TextStyle(color: Colors.white54),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'Selecciona una actividad e ingresa las unidades totales',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, String value, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 1.5),
              borderRadius: BorderRadius.circular(5),
              color: kBackgroundColor.withOpacity(0.8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, String value, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 1.5),
              borderRadius: BorderRadius.circular(5),
              color: kBackgroundColor.withOpacity(0.8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const Icon(Icons.calendar_today, color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField(String label, double value, Function(double) onChanged) {
    final controller = TextEditingController(text: value.toStringAsFixed(2));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.black, fontFamily: kFontFamily),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10),
            ),
            onChanged: (text) {
              final newValue = double.tryParse(text) ?? 0.0;
              onChanged(newValue);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showActivityDropdown() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kBackgroundColor,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Seleccionar Actividad',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.activities.length,
                  itemBuilder: (context, index) {
                    final activity = widget.activities[index];
                    return ListTile(
                      title: Text(
                        activity.name,
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: Colors.white,
                        ),
                      ),
                      subtitle: Text(
                        'Rendimiento: ${activity.performance} ${activity.unit}/día',
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: Colors.white70,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedActivity = activity;
                        });
                        Navigator.pop(context);
                        _calculateDuration();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultsSection() {
    final totalDays = _workDays.length;
    final endDate = _workDays.isNotEmpty ? _workDays.last.date : _startDate;
    final performance = double.tryParse(_selectedActivity!.performance) ?? 0.0;

    return Column(
      children: [
        _buildResultRow('Días de trabajo necesarios:', '$totalDays días'),
        _buildResultRow('Fecha de finalización:', 
            '${endDate.day}/${endDate.month}/${endDate.year}'),
        _buildResultRow('Unidades por día:', '${performance.toStringAsFixed(2)} ${_selectedActivity!.unit}'),
        _buildResultRow('Unidades totales:', '${_totalUnits.toStringAsFixed(2)} ${_selectedActivity!.unit}'),
      ],
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: kFontFamily,
              color: Colors.white,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: kFontFamily,
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGanttChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cronograma:',
          style: TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(5),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _workDays.length,
            itemBuilder: (context, index) {
              final workDay = _workDays[index];
              final progress = (index + 1) / _workDays.length;
              
              return Container(
                width: 60,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    // Day label
                    Container(
                      padding: const EdgeInsets.all(4),
                      color: kButtonColor,
                      child: Text(
                        'D${workDay.dayNumber}',
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Date
                    Container(
                      padding: const EdgeInsets.all(2),
                      color: Colors.white.withOpacity(0.1),
                      child: Text(
                        '${workDay.date.day}/${workDay.date.month}',
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          color: Colors.white,
                          fontSize: 8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Progress bar container
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white30),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Stack(
                          children: [
                            // Background
                            Container(
                              color: Colors.white.withOpacity(0.1),
                            ),
                            // Progress fill
                            Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: _getProgressColor(progress),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            // Progress text
                            Center(
                              child: Text(
                                '${workDay.cumulativeUnits.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  color: progress > 0.5 ? Colors.white : Colors.black,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildGanttLegend(),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.33) return Colors.green;
    if (progress < 0.66) return Colors.orange;
    return Colors.red;
  }

  Widget _buildGanttLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.green, 'Inicio'),
        const SizedBox(width: 15),
        _buildLegendItem(Colors.orange, 'Medio'),
        const SizedBox(width: 15),
        _buildLegendItem(Colors.red, 'Final'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class WorkDay {
  final DateTime date;
  final int dayNumber;
  final double unitsCompleted;
  final double cumulativeUnits;

  WorkDay({
    required this.date,
    required this.dayNumber,
    required this.unitsCompleted,
    required this.cumulativeUnits,
  });
}