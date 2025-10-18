import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../constants.dart';

const Color kDateSeparatorColor = Colors.red;

/// InvestmentChartFrame Widget
/// 
/// A comprehensive investment chart visualization component that displays:
/// - Interactive line chart with investment data
/// - Date range selection for filtering data
/// - Customizable chart appearance (colors, grid lines, background)
/// - Zoom and pan functionality with platform-specific controls:
///   - Desktop: Zoom buttons (disables scroll wheel zoom)
///   - Mobile: Pinch-to-zoom gestures
/// - Fixed X and Y axis labels that remain visible during zoom/pan
/// - Tooltips showing date and investment values on hover/tap
/// 
/// The chart uses InteractiveViewer for navigation and FL Chart for rendering,
/// with a custom implementation to separate the chart data from fixed axis labels.
class InvestmentChartFrame extends StatefulWidget {
  const InvestmentChartFrame({super.key});

  @override
  State<InvestmentChartFrame> createState() => _InvestmentChartFrameState();
}

class _InvestmentChartFrameState extends State<InvestmentChartFrame> {
  // Date range for filtering chart data
  DateTime _startDate = DateTime(2025, 2, 1);
  DateTime _endDate = DateTime(2025, 2, 11);

  // Chart configuration state
  double _minX = 0;          // Minimum X-axis value (days from start date)
  double _minY = 0;          // Minimum Y-axis value (investment amount)
  double _maxX = 10;         // Maximum X-axis value (days from start date)
  double _maxY = 2500;       // Maximum Y-axis value (investment amount)
  Color _gridLineColor = Colors.grey.withOpacity(0.3);      // Color for chart grid lines
  Color _chartBackgroundColor = Colors.white;               // Background color of the chart area

  // InteractiveViewer transformation state for zoom and pan
  final TransformationController _transformationController = TransformationController();
  bool _isInteracting = false;  // Track if user is currently interacting with the chart

  // Zoom state management
  double _zoomLevel = 1.0;      // Current zoom level (1.0 = 100%)
  final double _minZoom = 0.5;  // Minimum allowed zoom level (50%)
  final double _maxZoom = 4.0;  // Maximum allowed zoom level (400%)
  final double _zoomStep = 0.2; // Zoom increment/decrement step size

  // Sample investment data - in production, this would come from an API or database
  // Each FlSpot represents a data point: (days_from_start, investment_amount)
  final List<FlSpot> _investmentData = [
    const FlSpot(0, 1000),   // Day 0: $1000
    const FlSpot(1, 1200),   // Day 1: $1200
    const FlSpot(2, 900),    // Day 2: $900
    const FlSpot(3, 1500),   // Day 3: $1500
    const FlSpot(4, 1300),   // Day 4: $1300
    const FlSpot(5, 1800),   // Day 5: $1800
    const FlSpot(6, 1600),   // Day 6: $1600
    const FlSpot(7, 2000),   // Day 7: $2000
    const FlSpot(8, 1700),   // Day 8: $1700
    const FlSpot(9, 2200),   // Day 9: $2200
    const FlSpot(10, 2500),  // Day 10: $2500
  ];

  // Convert start date to X-axis value (days from reference date)
  double get _startDateX {
    return _startDate.difference(DateTime(2025, 2, 1)).inDays.toDouble();
  }

  // Convert end date to X-axis value (days from reference date)
  double get _endDateX {
    return _endDate.difference(DateTime(2025, 2, 1)).inDays.toDouble();
  }

  /// Filters investment data based on selected date range
  /// Returns only data points that fall within the start and end dates
  List<FlSpot> get _filteredData {
    return _investmentData.where((spot) {
      return spot.x >= _startDateX && spot.x <= _endDateX;
    }).toList();
  }

  /// Updates chart bounds when date range changes
  /// Automatically adjusts Y-axis to fit filtered data with 10% padding
  void _updateChartBounds() {
    setState(() {
      _minX = _startDateX;
      _maxX = _endDateX;
      // Auto-adjust Y-axis based on filtered data with 10% headroom
      if (_filteredData.isNotEmpty) {
        _maxY = _filteredData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) * 1.1;
        _minY = 0; // Ensure minY is always 0 for proper display (no negative investments)
      }
    });
  }

  /// Resets zoom and pan to initial state
  /// Called when date range changes or user clicks reset button
  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
    setState(() {
      _zoomLevel = 1.0;
    });
  }

  /// Increases zoom level by zoom step, clamped to maximum zoom
  /// Called when zoom in button is pressed
  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel + _zoomStep).clamp(_minZoom, _maxZoom);
      _applyZoom();
    });
  }

  /// Decreases zoom level by zoom step, clamped to minimum zoom
  /// Called when zoom out button is pressed
  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel - _zoomStep).clamp(_minZoom, _maxZoom);
      _applyZoom();
    });
  }

  /// Applies current zoom level to the transformation controller
  /// Creates a scale matrix and updates the InteractiveViewer
  void _applyZoom() {
    final matrix = Matrix4.identity();
    matrix.scale(_zoomLevel, _zoomLevel, 1.0);
    _transformationController.value = matrix;
  }

  /// Opens date picker dialog for selecting start or end date
  /// Validates that end date is not before start date
  /// Updates chart bounds and resets zoom after date selection
  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initialDate = isStart ? _startDate : _endDate;
    final firstDate = DateTime(2000);
    final lastDate = DateTime(2030);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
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
        if (isStart) {
          _startDate = picked;
          // Ensure end date is not before start date
          if (_startDate.isAfter(_endDate)) {
            _endDate = _startDate;
          }
        } else {
          // Validate that end date is not before start date
          if (picked.isBefore(_startDate)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('La fecha de fin debe ser posterior o igual a la fecha de inicio.'),
                backgroundColor: Colors.red,
              ),
            );
          } else {
            _endDate = picked;
          }
        }
        // Update chart bounds after date selection
        _updateChartBounds();
        // Reset zoom when dates change to show full selected range
        _resetZoom();
      });
    }
  }

  /// Shows settings popup dialog for customizing chart appearance
  /// Allows configuration of axis ranges, grid colors, and background colors
  void _showSettingsPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: kBackgroundColor,
              title: const Text(
                'Ajustar Configuración del Gráfico',
                style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Min X Input
                    _buildNumberInputField(
                      label: 'Mínimo X',
                      value: _minX,
                      onChanged: (value) => setState(() => _minX = value),
                    ),
                    const SizedBox(height: 10),

                    // Min Y Input
                    _buildNumberInputField(
                      label: 'Mínimo Y',
                      value: _minY,
                      onChanged: (value) => setState(() => _minY = value),
                    ),
                    const SizedBox(height: 10),

                    // Max X Input
                    _buildNumberInputField(
                      label: 'Máximo X',
                      value: _maxX,
                      onChanged: (value) => setState(() => _maxX = value),
                    ),
                    const SizedBox(height: 10),

                    // Max Y Input
                    _buildNumberInputField(
                      label: 'Máximo Y',
                      value: _maxY,
                      onChanged: (value) => setState(() => _maxY = value),
                    ),
                    const SizedBox(height: 20),

                    // Grid Line Color Picker
                    _buildColorPicker(
                      label: 'Color de Líneas de Grid',
                      currentColor: _gridLineColor,
                      onColorChanged: (color) => setState(() => _gridLineColor = color),
                    ),
                    const SizedBox(height: 10),

                    // Background Color Picker
                    _buildColorPicker(
                      label: 'Color de Fondo',
                      currentColor: _chartBackgroundColor,
                      onColorChanged: (color) => setState(() => _chartBackgroundColor = color),
                      includeWhiteBlack: true,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {});
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Aplicar',
                    style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Builds a number input field for chart configuration
  /// Used for setting min/max X and Y axis values
  Widget _buildNumberInputField({
    required String label,
    required double value,
    required Function(double) onChanged,
  }) {
    final controller = TextEditingController(text: value.toStringAsFixed(2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontFamily: kFontFamily),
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
              final newValue = double.tryParse(text);
              if (newValue != null) {
                onChanged(newValue);
              }
            },
          ),
        ),
      ],
    );
  }

  /// Builds a color picker section for chart appearance customization
  /// Shows a row of color options that can be selected
  Widget _buildColorPicker({
    required String label,
    required Color currentColor,
    required Function(Color) onColorChanged,
    bool includeWhiteBlack = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontFamily: kFontFamily),
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          children: [
            if (includeWhiteBlack) _buildColorOption(Colors.white, currentColor, onColorChanged),
            if (includeWhiteBlack) _buildColorOption(Colors.black, currentColor, onColorChanged),
            _buildColorOption(Colors.grey.withOpacity(0.3), currentColor, onColorChanged),
            _buildColorOption(Colors.blue.withOpacity(0.3), currentColor, onColorChanged),
            _buildColorOption(Colors.red.withOpacity(0.3), currentColor, onColorChanged),
            _buildColorOption(Colors.green.withOpacity(0.3), currentColor, onColorChanged),
            _buildColorOption(Colors.orange.withOpacity(0.3), currentColor, onColorChanged),
            _buildColorOption(Colors.purple.withOpacity(0.3), currentColor, onColorChanged),
          ],
        ),
      ],
    );
  }

  /// Builds an individual color option for the color picker
  /// Shows a colored box with border indication when selected
  Widget _buildColorOption(Color color, Color currentColor, Function(Color) onColorChanged) {
    return GestureDetector(
      onTap: () => onColorChanged(color),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: currentColor == color ? Colors.white : Colors.transparent,
            width: 2,
          ),
        ),
      ),
    );
  }

  /// Builds a date container widget for displaying and selecting dates
  /// Shows date in DD/MM/YY format with colored separators
  Widget _buildDateContainer(DateTime date, VoidCallback onTap) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString();
    final year = (date.year % 100).toString().padLeft(2, '0');

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(day, style: const TextStyle(color: kButtonColor, fontSize: 16)),
            const Text(' / ', style: TextStyle(color: kDateSeparatorColor, fontSize: 16)),
            Text(month, style: const TextStyle(color: kButtonColor, fontSize: 16)),
            const Text(' / ', style: TextStyle(color: kDateSeparatorColor, fontSize: 16)),
            Text(year, style: const TextStyle(color: kButtonColor, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  /// Builds the main chart content without axis labels
  /// Contains only the grid lines and investment data line
  Widget _buildChartContent() {
    // Ensure valid values to prevent NaN/Infinity errors with explicit double casting
    final double safeMinX = (_minX.isFinite ? _minX : 0).toDouble();
    final double safeMaxX = (_maxX.isFinite ? _maxX : 10).toDouble();
    final double safeMinY = (_minY.isFinite ? _minY : 0).toDouble();
    final double safeMaxY = (_maxY.isFinite ? _maxY : 2500).toDouble();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          drawHorizontalLine: true,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: _gridLineColor,
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: _gridLineColor,
              strokeWidth: 1,
            );
          },
        ),
        // Hide all titles since we'll draw them separately as fixed labels
        titlesData: const FlTitlesData(
          show: false,
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
            width: 1,
          ),
        ),
        minX: safeMinX,
        maxX: safeMaxX,
        minY: safeMinY,
        maxY: safeMaxY,
        lineBarsData: [
          LineChartBarData(
            spots: _filteredData,
            isCurved: true,                    // Smooth curve instead of straight lines
            color: kButtonColor,               // Main line color from constants
            barWidth: 3,                       // Line thickness
            isStrokeCapRound: true,            // Rounded line ends
            dotData: const FlDotData(show: true), // Show data points as dots
            belowBarData: BarAreaData(
              show: true,
              color: kButtonColor.withOpacity(0.3), // Area fill under the line
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: _chartBackgroundColor == Colors.black ? Colors.grey[800]! : Colors.white,
            tooltipBorder: BorderSide(color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.grey),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((touchedSpot) {
                // Convert X value back to date for display
                final date = DateTime(2025, 2, 1).add(Duration(days: touchedSpot.x.toInt()));
                final formattedDate = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year.toString().substring(2)}';
                return LineTooltipItem(
                  '$formattedDate\n\$${touchedSpot.y.toStringAsFixed(2)}',
                  TextStyle(
                    color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  /// Builds fixed Y-axis labels that remain visible during zoom/pan
  /// Calculates 5 evenly spaced labels based on current Y-axis range
  Widget _buildYAxisLabels() {
    final double safeMinY = (_minY.isFinite ? _minY : 0).toDouble();
    final double safeMaxY = (_maxY.isFinite ? _maxY : 2500).toDouble();

    // Calculate Y values for labels - 5 evenly spaced points
    final double range = safeMaxY - safeMinY;
    final int numberOfLabels = 5;
    final double step = range / (numberOfLabels - 1);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0, bottom: 38.0), // Bottom padding for X-axis space
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(numberOfLabels, (index) {
          final value = safeMaxY - (step * index); // Calculate value from top to bottom
          return Text(
            '\$${value.toInt()}',
            style: TextStyle(
              color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
              fontSize: 10,
            ),
          );
        }).reversed.toList(), // Reverse to display from bottom to top
      ),
    );
  }

  /// Builds fixed X-axis labels that remain visible during zoom/pan
  /// Calculates 6 evenly spaced labels based on current X-axis range
  Widget _buildXAxisLabels() {
    final double safeMinX = (_minX.isFinite ? _minX : 0).toDouble();
    final double safeMaxX = (_maxX.isFinite ? _maxX : 10).toDouble();

    // Calculate X values for labels - 6 evenly spaced points
    final double range = safeMaxX - safeMinX;
    final int numberOfLabels = 6;
    final double step = range / (numberOfLabels - 1);

    return Padding(
      padding: const EdgeInsets.only(left: 48.0, right: 8.0, top: 8.0, bottom: 8.0), // Left padding for Y-axis space
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(numberOfLabels, (index) {
          final value = safeMinX + (step * index); // Calculate value from left to right
          final date = DateTime(2025, 2, 1).add(Duration(days: value.toInt()));
          final day = date.day.toString();
          return Text(
            day, // Show only day number for X-axis
            style: TextStyle(
              color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
              fontSize: 10,
            ),
          );
        }),
      ),
    );
  }

  /// Builds zoom controls that only appear on desktop/web
  /// Provides zoom in, zoom out, and reset buttons with current zoom level display
  Widget _buildZoomControls() {
    if (!kIsWeb) return const SizedBox.shrink(); // Hide on mobile

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Current zoom level display
          Text(
            'Zoom: ${(_zoomLevel * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
          const SizedBox(width: 8),
          
          // Zoom out button
          IconButton(
            icon: const Icon(Icons.zoom_out, size: 18),
            color: Colors.white,
            onPressed: _zoomOut,
            tooltip: 'Zoom Out',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          
          // Zoom in button
          IconButton(
            icon: const Icon(Icons.zoom_in, size: 18),
            color: Colors.white,
            onPressed: _zoomIn,
            tooltip: 'Zoom In',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          const SizedBox(width: 4),
          
          // Reset zoom button
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            color: Colors.white,
            onPressed: _resetZoom,
            tooltip: 'Reset Zoom',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        children: <Widget>[
          // Chart title
          const Text(
            'Curva de Inversión',
            style: TextStyle(
              fontFamily: kFontFamily,
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          // Date selection and controls row
          // Uses SingleChildScrollView to handle overflow on small screens
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Start Date Container
                _buildDateContainer(
                  _startDate,
                  () => _selectDate(context, true),
                ),
                const SizedBox(width: 10),

                // End Date Container
                _buildDateContainer(
                  _endDate,
                  () => _selectDate(context, false),
                ),
                const SizedBox(width: 15),

                // Color Settings Button
                OutlinedButton(
                  onPressed: () => _showSettingsPopup(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white, width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Colores',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Zoom controls (desktop only)
          _buildZoomControls(),

          // Main chart container
          Container(
            height: MediaQuery.of(context).size.width * 0.85, // Square aspect ratio based on screen width
            decoration: BoxDecoration(
              color: _chartBackgroundColor,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Colors.white), // Outer border
            ),
            child: Stack(
              children: [
                // Pannable chart content (grid and data only)
                // Positioned with padding to make space for fixed axis labels
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 40.0, bottom: 30.0), // Space for fixed Y and X axes
                    child: ClipRect(
                      child: InteractiveViewer(
                        transformationController: _transformationController,
                        boundaryMargin: const EdgeInsets.all(20),
                        minScale: _minZoom,
                        maxScale: _maxZoom,
                        panEnabled: true,                    // Always allow panning
                        scaleEnabled: !kIsWeb,               // Disable pinch-to-zoom on desktop, keep on mobile
                        constrained: true,
                        onInteractionStart: (details) {
                          setState(() {
                            _isInteracting = true;
                          });
                        },
                        onInteractionEnd: (details) {
                          setState(() {
                            _isInteracting = false;
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          child: _buildChartContent(),
                        ),
                      ),
                    ),
                  ),
                ),

                // Fixed Y-axis labels (left side)
                // These remain static while chart content pans/zooms
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 30, // Space for X-axis labels
                  child: _buildYAxisLabels(),
                ),

                // Fixed X-axis labels (bottom side)
                // These remain static while chart content pans/zooms
                Positioned(
                  left: 40, // Space for Y-axis labels
                  right: 0,
                  bottom: 8,
                  child: _buildXAxisLabels(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Platform-specific usage instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              kIsWeb 
                  ? 'Usa los botones de zoom para acercar/alejar • Arrastra para desplazar'
                  : 'Usa gestos: Pizca para hacer zoom • Dos dedos para desplazar',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
                fontFamily: kFontFamily,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }
}