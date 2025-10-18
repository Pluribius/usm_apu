// lib/widgets/activity_duration_calculator.dart
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/activity_model.dart';

/// ActivityDurationCalculator Widget
/// 
/// A comprehensive project scheduling and duration calculation tool that:
/// • Calculates work days needed based on total units and daily performance rates
/// • Generates work schedules excluding weekends (Saturday and Sunday)
/// • Provides visual Gantt chart representation of the project timeline
/// • Allows interactive date selection and unit quantity adjustments
/// • Updates activity data with calculated duration and work schedule
/// 
/// Key Features:
/// - Real-time duration calculation based on performance metrics
/// - Visual progress tracking with color-coded Gantt bars
/// - Automatic weekend exclusion in schedule generation
/// - Interactive start date selection with calendar picker
/// - Cumulative progress tracking across work days
/// - Responsive design with consistent app theming
/// 
/// Usage: This widget is typically used in construction project management
/// to calculate how long an activity will take based on crew performance
/// and to generate a visual work schedule for project planning.
class ActivityDurationCalculator extends StatefulWidget {
  final Activity activity;                    // The activity to calculate duration for
  final Function(Activity) onActivityUpdated; // Callback when activity is updated with new schedule

  const ActivityDurationCalculator({
    super.key,
    required this.activity,
    required this.onActivityUpdated,
  });

  @override
  State<ActivityDurationCalculator> createState() => _ActivityDurationCalculatorState();
}

class _ActivityDurationCalculatorState extends State<ActivityDurationCalculator> {
  late Activity _currentActivity; // Current activity being calculated
  DateTime _startDate = DateTime.now(); // Project start date
  double _totalUnits = 0.0; // Total units to complete
  List<WorkDay> _workDays = []; // Generated work schedule

  @override
  void initState() {
    super.initState();
    // Initialize with activity data from parent widget
    _currentActivity = widget.activity;
    _startDate = widget.activity.startDate ?? DateTime.now();
    _totalUnits = widget.activity.quantity;
    _workDays = widget.activity.workDays;
  }

  /// Calculates the activity duration and generates work schedule
  /// 
  /// This method:
  /// 1. Validates performance and total units inputs
  /// 2. Calculates total work days needed (rounded up)
  /// 3. Generates work schedule excluding weekends
  /// 4. Updates the activity with new duration and schedule
  /// 5. Notifies parent widget of the updated activity
  void _calculateDuration() {
    // Parse performance rate from string to double, default to 0 if invalid
    final performance = double.tryParse(_currentActivity.rendimiento) ?? 0.0;
    
    // Validate inputs - both performance and total units must be positive
    if (performance <= 0 || _totalUnits <= 0) return;

    // Calculate total work days needed, rounding up to ensure all units are completed
    final totalDays = (_totalUnits / performance).ceil();
    _workDays = []; // Clear existing work days

    DateTime currentDate = _startDate;
    int daysAdded = 0;

    // Generate work schedule excluding weekends
    // Continue until we've added the required number of work days
    while (daysAdded < totalDays) {
      // Skip weekends (Saturday = 6, Sunday = 7)
      if (currentDate.weekday != DateTime.saturday && currentDate.weekday != DateTime.sunday) {
        // Add work day with cumulative progress tracking
        _workDays.add(WorkDay(
          date: currentDate,
          dayNumber: daysAdded + 1,
          unitsCompleted: performance,
          cumulativeUnits: (daysAdded + 1) * performance,
        ));
        daysAdded++;
      }
      // Move to next day regardless of whether it's a work day or weekend
      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Create updated activity with new schedule and calculated duration
    final updatedActivity = Activity(
      name: _currentActivity.name,
      number: _currentActivity.number,
      rendimiento: _currentActivity.rendimiento,
      unit: _currentActivity.unit,
      materialesTotal: _currentActivity.materialesTotal,
      equiposTotal: _currentActivity.equiposTotal,
      obrerosTotal: _currentActivity.obrerosTotal,
      prestaciones: _currentActivity.prestaciones,
      bono: _currentActivity.bono,
      manoDeObra: _currentActivity.manoDeObra,
      unitarioManoDeObra: _currentActivity.unitarioManoDeObra,
      unitarioMaterial: _currentActivity.unitarioMaterial,
      unitarioEquipo: _currentActivity.unitarioEquipo,
      subtotal: _currentActivity.subtotal,
      administracion: _currentActivity.administracion,
      utilidad: _currentActivity.utilidad,
      apu: _currentActivity.apu,
      createdAt: _currentActivity.createdAt,
      quantity: _totalUnits,
      workers: _currentActivity.workers,
      dailyHours: _currentActivity.dailyHours,
      duration: _workDays.length.toDouble(), // Update duration with calculated value
      startDate: _startDate,
      workDays: _workDays, // Add generated work schedule
    );

    // Update local state with new activity data
    setState(() {
      _currentActivity = updatedActivity;
    });

    // Notify parent widget of updated activity
    widget.onActivityUpdated(updatedActivity);
  }

  /// Opens date picker for selecting project start date
  /// 
  /// Uses Flutter's built-in date picker with custom theming to match app design
  /// Automatically recalculates duration when new date is selected
  void _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        // Custom theme to match app color scheme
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
    
    // Update start date if user selected a valid date
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
      _calculateDuration(); // Recalculate schedule with new start date
    }
  }

  /// Updates total units and triggers recalculation
  /// 
  /// Called when user changes the total units input field
  /// Automatically recalculates the entire schedule
  void _updateTotalUnits(double value) {
    setState(() {
      _totalUnits = value;
    });
    _calculateDuration();
  }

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
        child: Column(
          children: [
            // Header Section - Title of the calculator
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: kButtonColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: const Center(
                child: Text(
                  'Activity Duration Calculator',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Input Section - User inputs and configuration
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  // Current Activity Info - Display only
                  _buildInfoRow(
                    'Current Activity:',
                    _currentActivity.name,
                  ),
                  const SizedBox(height: 10),

                  // Start Date Selection - Interactive date picker
                  _buildDateField(
                    'Start Date:',
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    _selectStartDate,
                  ),
                  const SizedBox(height: 15),

                  // Total Units Input - Editable quantity field
                  _buildNumberField(
                    'Total Units to Complete:',
                    _totalUnits,
                    _updateTotalUnits,
                  ),
                  const SizedBox(height: 15),

                  // Performance Information - Display only from activity
                  _buildInfoRow(
                    'Performance:',
                    '${_currentActivity.rendimiento} ${_currentActivity.unit}/day',
                  ),
                  const SizedBox(height: 10),

                  // Calculate Button - Triggers duration calculation
                  ElevatedButton(
                    onPressed: _calculateDuration,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Colors.white, width: 1.5),
                      ),
                    ),
                    child: const Text(
                      'Calculate Duration',
                      style: TextStyle(fontFamily: kFontFamily),
                    ),
                  ),
                ],
              ),
            ),

            // Results Section - Displayed only when calculation is complete
            if (_workDays.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    const Divider(color: Colors.white54),
                    const SizedBox(height: 10),
                    _buildResultsSection(), // Summary results display
                    const SizedBox(height: 20),
                    _buildGanttChart(), // Visual timeline representation
                  ],
                ),
              )
            // Prompt messages when no calculation has been performed
            else if (_totalUnits > 0)
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'Press calculate to see duration',
                  style: TextStyle(color: Colors.white54),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'Enter total units and press calculate',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Builds a date selection field with calendar icon
  /// 
  /// Creates an interactive field that opens date picker when tapped
  /// Displays selected date in DD/MM/YYYY format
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

  /// Builds a numeric input field for total units
  /// 
  /// Creates an editable text field for entering total units
  /// Automatically updates calculation when value changes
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
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(5),
            color: kBackgroundColor.withOpacity(0.8),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true), // Allow decimal numbers
            style: const TextStyle(
              color: Colors.white, 
              fontFamily: kFontFamily,
              fontSize: 16,
            ),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 10),
              border: InputBorder.none,
            ),
            onChanged: (text) {
              // Parse input to double, default to 0 if invalid
              final newValue = double.tryParse(text) ?? 0.0;
              onChanged(newValue);
            },
          ),
        ),
      ],
    );
  }

  /// Builds an information row with label and value
  /// 
  /// Used for displaying read-only information in a consistent format
  /// Label on left, value on right with bold styling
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

  /// Builds the results summary section
  /// 
  /// Displays key calculation results in a clean, readable format
  /// Shows work days needed, completion date, performance, and total units
  Widget _buildResultsSection() {
    final totalDays = _workDays.length;
    final endDate = _workDays.isNotEmpty ? _workDays.last.date : _startDate;
    final performance = double.tryParse(_currentActivity.rendimiento) ?? 0.0;

    return Column(
      children: [
        _buildResultRow('Work days needed:', '$totalDays days'),
        _buildResultRow('Completion date:', 
            '${endDate.day}/${endDate.month}/${endDate.year}'),
        _buildResultRow('Units per day:', '${performance.toStringAsFixed(2)} ${_currentActivity.unit}'),
        _buildResultRow('Total units:', '${_totalUnits.toStringAsFixed(2)} ${_currentActivity.unit}'),
      ],
    );
  }

  /// Builds a single result row for the results section
  /// 
  /// Consistent styling for each result line with proper spacing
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

  /// Builds a horizontal Gantt chart showing the work schedule
  /// 
  /// Visual timeline representation of the project schedule with:
  /// - Day labels (D1, D2, etc.)
  /// - Date display (day/month)
  /// - Progress bars showing cumulative units completed
  /// - Color-coded progress indication (green→orange→red)
  Widget _buildGanttChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Schedule:',
          style: TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(5),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal, // Horizontal scrolling for timeline
            itemCount: _workDays.length,
            itemBuilder: (context, index) {
              final workDay = _workDays[index];
              final progress = (index + 1) / _workDays.length; // Progress percentage (0.0 to 1.0)
              
              return Container(
                width: 50, // Fixed width for each day column
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    // Day label (D1, D2, etc.)
                    Container(
                      padding: const EdgeInsets.all(4),
                      color: kBackgroundColor,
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
                    // Date display (day/month)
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
                    // Progress bar showing cumulative units
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white30),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Stack(
                          children: [
                            // Background - light fill for empty portion
                            Container(
                              color: Colors.white.withOpacity(0.1),
                            ),
                            // Progress fill - color-coded based on progress percentage
                            Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: _getProgressColor(progress),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            // Cumulative units text - changes color for readability
                            Center(
                              child: Text(
                                '${workDay.cumulativeUnits.toStringAsFixed(0)}',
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
        _buildGanttLegend(), // Color coding legend
      ],
    );
  }

  /// Returns progress color based on completion percentage
  /// 
  /// Color coding scheme:
  /// • Green: 0-33% complete (start of project)
  /// • Orange: 33-66% complete (middle phase)
  /// • Red: 66-100% complete (final phase)
  Color _getProgressColor(double progress) {
    if (progress < 0.33) return Colors.green;
    if (progress < 0.66) return Colors.orange;
    return Colors.red;
  }

  /// Builds legend for Gantt chart color coding
  /// 
  /// Helps users understand the color progression in the timeline
  Widget _buildGanttLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.green, 'Start'),
        const SizedBox(width: 15),
        _buildLegendItem(Colors.orange, 'Middle'),
        const SizedBox(width: 15),
        _buildLegendItem(Colors.red, 'End'),
      ],
    );
  }

  /// Builds a single legend item with color box and label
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