import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';

const Color kDateSeparatorColor = Colors.red;

class InvestmentChartFrame extends StatefulWidget {
  const InvestmentChartFrame({super.key});

  @override
  State<InvestmentChartFrame> createState() => _InvestmentChartFrameState();
}

class _InvestmentChartFrameState extends State<InvestmentChartFrame> {
  DateTime _startDate = DateTime(2025, 2, 1);
  DateTime _endDate = DateTime(2025, 2, 11);

  // Chart configuration state
  double _minX = 0;
  double _minY = 0;
  double _maxX = 10;
  double _maxY = 2500;
  Color _gridLineColor = Colors.grey.withOpacity(0.3);
  Color _chartBackgroundColor = Colors.white;

  // InteractiveViewer transformation state
  final TransformationController _transformationController = TransformationController();
  bool _isInteracting = false;

  // Sample investment data - replace with your actual data
  final List<FlSpot> _investmentData = [
    const FlSpot(0, 1000),
    const FlSpot(1, 1200),
    const FlSpot(2, 900),
    const FlSpot(3, 1500),
    const FlSpot(4, 1300),
    const FlSpot(5, 1800),
    const FlSpot(6, 1600),
    const FlSpot(7, 2000),
    const FlSpot(8, 1700),
    const FlSpot(9, 2200),
    const FlSpot(10, 2500),
  ];

  // Convert dates to X-axis values
  double get _startDateX {
    return _startDate.difference(DateTime(2025, 2, 1)).inDays.toDouble();
  }

  double get _endDateX {
    return _endDate.difference(DateTime(2025, 2, 1)).inDays.toDouble();
  }

  // Filter data based on selected date range
  List<FlSpot> get _filteredData {
    return _investmentData.where((spot) {
      return spot.x >= _startDateX && spot.x <= _endDateX;
    }).toList();
  }

  // Update chart bounds when dates change
  void _updateChartBounds() {
    setState(() {
      _minX = _startDateX;
      _maxX = _endDateX;
      // Auto-adjust Y-axis based on filtered data
      if (_filteredData.isNotEmpty) {
        _maxY = _filteredData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) * 1.1;
        _minY = 0; // Ensure minY is always 0 for proper display
      }
    });
  }

  // Reset zoom and pan to initial state
  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  // 3. Date selection and validation logic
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
          if (_startDate.isAfter(_endDate)) {
            _endDate = _startDate;
          }
        } else {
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
        // Reset zoom when dates change
        _resetZoom();
      });
    }
  }

  // Show settings popup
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

  // Helper function for the date box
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

  // Build the Line Chart without axis labels (just grid and data)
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
        // Hide all titles since we'll draw them separately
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
            isCurved: true,
            color: kButtonColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: kButtonColor.withOpacity(0.3),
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

  // Build fixed Y-axis labels
  Widget _buildYAxisLabels() {
    final double safeMinY = (_minY.isFinite ? _minY : 0).toDouble();
    final double safeMaxY = (_maxY.isFinite ? _maxY : 2500).toDouble();

    // Calculate Y values for labels
    final double range = safeMaxY - safeMinY;
    final int numberOfLabels = 5;
    final double step = range / (numberOfLabels - 1);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0, bottom: 38.0), // Bottom padding for X-axis space
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(numberOfLabels, (index) {
          final value = safeMaxY - (step * index);
          return Text(
            '\$${value.toInt()}',
            style: TextStyle(
              color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
              fontSize: 10,
            ),
          );
        }).reversed.toList(),
      ),
    );
  }

  // Build fixed X-axis labels
  Widget _buildXAxisLabels() {
    final double safeMinX = (_minX.isFinite ? _minX : 0).toDouble();
    final double safeMaxX = (_maxX.isFinite ? _maxX : 10).toDouble();

    // Calculate X values for labels
    final double range = safeMaxX - safeMinX;
    final int numberOfLabels = 6;
    final double step = range / (numberOfLabels - 1);

    return Padding(
      padding: const EdgeInsets.only(left: 48.0, right: 8.0, top: 8.0, bottom: 8.0), // Left padding for Y-axis space
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(numberOfLabels, (index) {
          final value = safeMinX + (step * index);
          final date = DateTime(2025, 2, 1).add(Duration(days: value.toInt()));
          final day = date.day.toString();
          return Text(
            day,
            style: TextStyle(
              color: _chartBackgroundColor == Colors.black ? Colors.white : Colors.black,
              fontSize: 10,
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        children: <Widget>[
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

          // Use SingleChildScrollView for the button row to prevent overflow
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

                // 'Ajustar Colores' Button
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

          // Fixed chart container with proper constraints
          Container(
            height: MediaQuery.of(context).size.width * 0.85, // Square based on screen width
            decoration: BoxDecoration(
              color: _chartBackgroundColor,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Colors.white),
            ),
            child: Stack(
              children: [
                // Pannable chart content (grid and data only)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 40.0, bottom: 30.0), // Space for fixed axes
                    child: ClipRect(
                      child: InteractiveViewer(
                        transformationController: _transformationController,
                        boundaryMargin: const EdgeInsets.all(20),
                        minScale: 0.5,
                        maxScale: 4.0,
                        panEnabled: true,
                        scaleEnabled: true,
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
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 30, // Space for X-axis
                  child: _buildYAxisLabels(),
                ),

                // Fixed X-axis labels (bottom side)
                Positioned(
                  left: 40, // Space for Y-axis
                  right: 0,
                  bottom: 8,
                  child: _buildXAxisLabels(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Gesture Instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Usa gestos: Pizca para hacer zoom • Dos dedos para desplazar',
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