
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/activity_model.dart';

/// Screen for creating/editing activity details with APU (Analytical Unit Price) calculations
class ActivityDetailScreen extends StatefulWidget {
  final Function(Activity)? onSave; // Callback function to save the activity

  const ActivityDetailScreen({super.key, this.onSave});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  // TextEditingControllers for header fields (basic activity information)
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _performanceController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _bonoController = TextEditingController();

  // Activity Duration Calculator Controllers
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _workersController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _dailyHoursController = TextEditingController();

  // Lists to manage dynamic table rows for each resource type
  List<Map<String, TextEditingController>> _obrerosRows = []; // Workers/Labor rows
  List<Map<String, TextEditingController>> _equiposRows = []; // Equipment rows
  List<Map<String, TextEditingController>> _materialesRows = []; // Materials rows

  // Total controllers for each resource section (read-only display)
  final TextEditingController _obrerosTotalController = TextEditingController();
  final TextEditingController _equiposTotalController = TextEditingController();
  final TextEditingController _materialesTotalController = TextEditingController();

  // APU Calculation field controllers (most are read-only results)
  final TextEditingController _prestacionesController = TextEditingController(); // Benefits (400% of labor)
  final TextEditingController _manoDeObraController = TextEditingController(); // Total labor cost
  final TextEditingController _unitarioManoDeObraController = TextEditingController(); // Unit labor cost
  final TextEditingController _unitarioMaterialController = TextEditingController(); // Unit material cost
  final TextEditingController _unitarioEquipoController = TextEditingController(); // Unit equipment cost
  final TextEditingController _subtotalController = TextEditingController(); // Subtotal before overhead/profit
  final TextEditingController _administracionController = TextEditingController(); // Administration overhead (15%)
  final TextEditingController _utilidadController = TextEditingController(); // Profit/Contingencies (10%)
  final TextEditingController _apuController = TextEditingController(); // Final Analytical Unit Price

  @override
  void initState() {
    super.initState();
    // Initialize with one empty row for each resource section
    _addObreroRow();
    _addEquipoRow();
    _addMaterialRow();
    
    // Calculate initial totals
    _updateAllTotals();
    
    // Add listeners to recalculate when bono or performance values change
    _bonoController.addListener(_updateAllCalculations);
    _performanceController.addListener(_updateAllCalculations);
    
    // Add listeners for duration calculator
    _quantityController.addListener(_calculateDuration);
    _workersController.addListener(_calculateDuration);
    _performanceController.addListener(_calculateDuration);
    _dailyHoursController.addListener(_calculateDuration);
  }

  @override
  void dispose() {
    // Dispose all controllers to prevent memory leaks
    _nameController.dispose();
    _numberController.dispose();
    _performanceController.dispose();
    _unitController.dispose();
    _bonoController.dispose();
    
    // Dispose duration calculator controllers
    _quantityController.dispose();
    _workersController.dispose();
    _durationController.dispose();
    _dailyHoursController.dispose();
    
    _obrerosTotalController.dispose();
    _equiposTotalController.dispose();
    _materialesTotalController.dispose();
    _prestacionesController.dispose();
    _manoDeObraController.dispose();
    _unitarioManoDeObraController.dispose();
    _unitarioMaterialController.dispose();
    _unitarioEquipoController.dispose();
    _subtotalController.dispose();
    _administracionController.dispose();
    _utilidadController.dispose();
    _apuController.dispose();
    _disposeAllControllers();
    super.dispose();
  }

  /// Dispose all dynamic row controllers for workers, equipment and materials
  void _disposeAllControllers() {
    for (var row in _obrerosRows) {
      row.values.forEach((controller) => controller.dispose());
    }
    for (var row in _equiposRows) {
      row.values.forEach((controller) => controller.dispose());
    }
    for (var row in _materialesRows) {
      row.values.forEach((controller) => controller.dispose());
    }
  }

  // ========== ACTIVITY DURATION CALCULATOR METHODS ==========

  /// Calculate activity duration based on quantity, workers, performance and daily hours
  void _calculateDuration() {
    final quantity = _parseDouble(_quantityController.text);
    final workers = _parseDouble(_workersController.text);
    final performance = _parseDouble(_performanceController.text);
    final dailyHours = _parseDouble(_dailyHoursController.text);

    // Avoid division by zero
    if (performance > 0 && workers > 0 && dailyHours > 0) {
      // Calculate total work hours needed: (quantity / performance) * workers
      final totalWorkHours = (quantity / performance) * workers;
      
      // Calculate duration in days: total work hours / daily hours
      final durationInDays = totalWorkHours / dailyHours;
      
      setState(() {
        _durationController.text = durationInDays.toStringAsFixed(2);
      });
    } else {
      setState(() {
        _durationController.text = '0.00';
      });
    }
  }

  /// Build the activity duration calculator section
  Widget _buildDurationCalculatorSection() {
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
              const Text(
                'Activity Duration Calculator',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              
              // Input fields for duration calculation
              _buildDurationTextField('Total Quantity', _quantityController, 'e.g., 100'),
              _buildDurationTextField('Number of Workers', _workersController, 'e.g., 5'),
              _buildDurationTextField('Daily Working Hours', _dailyHoursController, 'e.g., 8'),
              
              const SizedBox(height: 10),
              
              // Result field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated Duration (Days):',
                    style: TextStyle(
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
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      _durationController.text.isEmpty ? '0.00' : _durationController.text,
                      style: const TextStyle(
                        fontFamily: kFontFamily, 
                        color: Colors.white, 
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 10),
              
              // Help text
              const Text(
                'Note: Performance rate is taken from the field above',
                style: TextStyle(
                  fontFamily: kFontFamily,
                  color: Colors.white70,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build a text field for duration calculator with consistent styling
  Widget _buildDurationTextField(String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            fontFamily: kFontFamily,
            color: Colors.white,
            fontSize: 14,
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
            style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 16),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white54, fontFamily: kFontFamily),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // ========== ROW MANAGEMENT METHODS ==========

  /// Add a new worker/labor row with appropriate controllers and listeners
  void _addObreroRow() {
    setState(() {
      final salarioController = TextEditingController(); // Salary controller
      final cantController = TextEditingController(); // Quantity controller
      final totalController = TextEditingController(); // Row total controller
      
      // Add listeners to recalculate totals when salary or quantity changes
      salarioController.addListener(_updateObrerosTotal);
      cantController.addListener(_updateObrerosTotal);
      
      _obrerosRows.add({
        'Cargo': TextEditingController(), // Job position/role
        'Salario': salarioController, // Salary amount
        'Cant': cantController, // Quantity of workers
        'Total': totalController, // Row total (salary * quantity)
      });
    });
    _updateObrerosTotal(); // Recalculate section total
  }

  /// Add a new equipment row with appropriate controllers and listeners
  void _addEquipoRow() {
    setState(() {
      final cantController = TextEditingController(); // Quantity controller
      final depController = TextEditingController(); // Depreciation/duration controller
      final precioController = TextEditingController(); // Price controller
      final totalController = TextEditingController(); // Row total controller
      
      // Add listeners to recalculate totals when any value changes
      cantController.addListener(_updateEquiposTotal);
      depController.addListener(_updateEquiposTotal);
      precioController.addListener(_updateEquiposTotal);
      
      _equiposRows.add({
        'Equipo': TextEditingController(), // Equipment name
        'UND': TextEditingController(), // Unit of measurement
        'Cant': cantController, // Quantity
        'Dep': depController, // Depreciation or usage duration
        'Precio': precioController, // Price per unit
        'Total': totalController, // Row total (quantity * dep * price)
      });
    });
    _updateEquiposTotal(); // Recalculate section total
  }

  /// Add a new material row with appropriate controllers and listeners
  void _addMaterialRow() {
    setState(() {
      final cantController = TextEditingController(); // Quantity controller
      final precioController = TextEditingController(); // Price controller
      final totalController = TextEditingController(); // Row total controller
      
      // Add listeners to recalculate totals when quantity or price changes
      cantController.addListener(_updateMaterialesTotal);
      precioController.addListener(_updateMaterialesTotal);
      
      _materialesRows.add({
        'Material': TextEditingController(), // Material name
        'UND': TextEditingController(), // Unit of measurement
        'Cant': cantController, // Quantity
        'Precio': precioController, // Price per unit
        'Total': totalController, // Row total (quantity * price)
      });
    });
    _updateMaterialesTotal(); // Recalculate section total
  }

  // ========== ROW DELETION METHODS ==========

  /// Delete a worker row at specified index with swipe confirmation
  void _deleteObreroRow(int index) {
    setState(() {
      _obrerosRows[index].values.forEach((controller) => controller.dispose());
      _obrerosRows.removeAt(index);
    });
    _updateObrerosTotal(); // Recalculate section total after deletion
  }

  /// Delete an equipment row at specified index with swipe confirmation
  void _deleteEquipoRow(int index) {
    setState(() {
      _equiposRows[index].values.forEach((controller) => controller.dispose());
      _equiposRows.removeAt(index);
    });
    _updateEquiposTotal(); // Recalculate section total after deletion
  }

  /// Delete a material row at specified index with swipe confirmation
  void _deleteMaterialRow(int index) {
    setState(() {
      _materialesRows[index].values.forEach((controller) => controller.dispose());
      _materialesRows.removeAt(index);
    });
    _updateMaterialesTotal(); // Recalculate section total after deletion
  }

  // ========== CALCULATION METHODS ==========

  /// Calculate and update workers/labor section total
  void _updateObrerosTotal() {
    double sectionTotal = 0.0;
    
    for (var row in _obrerosRows) {
      final salario = _parseDouble(row['Salario']?.text ?? '0');
      final cant = _parseDouble(row['Cant']?.text ?? '0');
      final rowTotal = salario * cant; // Calculate row total (salary * quantity)
      
      row['Total']?.text = rowTotal.toStringAsFixed(2); // Update row total display
      sectionTotal += rowTotal; // Add to section total
    }
    
    _obrerosTotalController.text = sectionTotal.toStringAsFixed(2); // Update section total display
    _updateAllCalculations(); // Trigger full recalculation
  }

  /// Calculate and update equipment section total
  void _updateEquiposTotal() {
    double sectionTotal = 0.0;
    
    for (var row in _equiposRows) {
      final cant = _parseDouble(row['Cant']?.text ?? '0');
      final dep = _parseDouble(row['Dep']?.text ?? '0');
      final precio = _parseDouble(row['Precio']?.text ?? '0');
      final rowTotal = (cant * dep) * precio; // Calculate row total (quantity * depreciation * price)
      
      row['Total']?.text = rowTotal.toStringAsFixed(2); // Update row total display
      sectionTotal += rowTotal; // Add to section total
    }
    
    _equiposTotalController.text = sectionTotal.toStringAsFixed(2); // Update section total display
    _updateAllCalculations(); // Trigger full recalculation
  }

  /// Calculate and update materials section total
  void _updateMaterialesTotal() {
    double sectionTotal = 0.0;
    
    for (var row in _materialesRows) {
      final precio = _parseDouble(row['Precio']?.text ?? '0');
      final cant = _parseDouble(row['Cant']?.text ?? '0');
      final rowTotal = precio * cant; // Calculate row total (price * quantity)
      
      row['Total']?.text = rowTotal.toStringAsFixed(2); // Update row total display
      sectionTotal += rowTotal; // Add to section total
    }
    
    _materialesTotalController.text = sectionTotal.toStringAsFixed(2); // Update section total display
    _updateAllCalculations(); // Trigger full recalculation
  }

  /// Perform all APU (Analytical Unit Price) calculations based on current values
  void _updateAllCalculations() {
    final obrerosTotal = _parseDouble(_obrerosTotalController.text);
    final equiposTotal = _parseDouble(_equiposTotalController.text);
    final materialesTotal = _parseDouble(_materialesTotalController.text);
    final bono = _parseDouble(_bonoController.text); // Bonus amount
    final performance = _parseDouble(_performanceController.text); // Performance/Productivity rate

    // Prestaciones (Benefits) - 400% of labor total (standard calculation)
    final prestaciones = obrerosTotal * 4.0;
    _prestacionesController.text = prestaciones.toStringAsFixed(2);

    // Mano de Obra (Total Labor Cost) = base labor + benefits + bonus
    final manoDeObra = obrerosTotal + prestaciones + bono;
    _manoDeObraController.text = manoDeObra.toStringAsFixed(2);

    // Unit Costs (cost per performance unit)
    final unitarioManoDeObra = performance > 0 ? manoDeObra / performance : 0;
    final unitarioMaterial = performance > 0 ? materialesTotal / performance : 0;
    final unitarioEquipo = performance > 0 ? equiposTotal / performance : 0;

    _unitarioManoDeObraController.text = unitarioManoDeObra.toStringAsFixed(2);
    _unitarioMaterialController.text = unitarioMaterial.toStringAsFixed(2);
    _unitarioEquipoController.text = unitarioEquipo.toStringAsFixed(2);

    // Subtotal (sum of all unit costs)
    final subtotal = unitarioManoDeObra + unitarioMaterial + unitarioEquipo;
    _subtotalController.text = subtotal.toStringAsFixed(2);

    // Administración (Administration Overhead) - 15% of subtotal
    final administracion = subtotal * 0.15;
    _administracionController.text = administracion.toStringAsFixed(2);

    // Utilidad (Profit/Contingencies) - 10% of subtotal
    final utilidad = subtotal * 0.10;
    _utilidadController.text = utilidad.toStringAsFixed(2);

    // APU (Analytical Unit Price) - subtotal + overhead + profit
    final apu = subtotal + administracion + utilidad;
    _apuController.text = apu.toStringAsFixed(2);
  }

  /// Update all section totals (convenience method)
  void _updateAllTotals() {
    _updateObrerosTotal();
    _updateEquiposTotal();
    _updateMaterialesTotal();
  }

  /// Safely parse text to double, handling comma decimal separators
  double _parseDouble(String text) {
    final cleanText = text.replaceAll(',', '.'); // Replace commas with periods for parsing
    return double.tryParse(cleanText) ?? 0.0; // Return 0.0 if parsing fails
  }

  // ========== VALIDATION AND SAVE METHODS ==========

  /// Validate if the activity has all required fields and valid totals
  bool _isValidActivity() {
    final materialesTotal = _parseDouble(_materialesTotalController.text);
    final equiposTotal = _parseDouble(_equiposTotalController.text);
    final obrerosTotal = _parseDouble(_obrerosTotalController.text);
    final name = _nameController.text.trim();
    final number = _numberController.text.trim();

    return name.isNotEmpty && 
           number.isNotEmpty && 
           materialesTotal > 1 && 
           equiposTotal > 1 && 
           obrerosTotal > 1;
  }

  /// Save the activity if valid, otherwise show error message
  void _saveActivity() {
    if (!_isValidActivity()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Each section must have a total greater than 1 and Name and Number fields are required'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Create Activity object with all calculated values
    final activity = Activity(
      name: _nameController.text,
      number: _numberController.text,
      performance: _performanceController.text,
      unit: _unitController.text,
      materialesTotal: _parseDouble(_materialesTotalController.text),
      equiposTotal: _parseDouble(_equiposTotalController.text),
      obrerosTotal: _parseDouble(_obrerosTotalController.text),
      prestaciones: _parseDouble(_prestacionesController.text),
      bono: _parseDouble(_bonoController.text),
      manoDeObra: _parseDouble(_manoDeObraController.text),
      unitarioManoDeObra: _parseDouble(_unitarioManoDeObraController.text),
      unitarioMaterial: _parseDouble(_unitarioMaterialController.text),
      unitarioEquipo: _parseDouble(_unitarioEquipoController.text),
      subtotal: _parseDouble(_subtotalController.text),
      administracion: _parseDouble(_administracionController.text),
      utilidad: _parseDouble(_utilidadController.text),
      apu: _parseDouble(_apuController.text),
      // Add duration calculator values to the activity
      quantity: _parseDouble(_quantityController.text),
      workers: _parseDouble(_workersController.text),
      dailyHours: _parseDouble(_dailyHoursController.text),
      duration: _parseDouble(_durationController.text),
      createdAt: DateTime.now(),
    );

    widget.onSave?.call(activity); // Call the save callback
    Navigator.of(context).pop(); // Close the screen
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Activity saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ========== WIDGET BUILDING METHODS ==========

  /// Build a labeled text field with consistent styling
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

  /// Build a table section for workers, equipment or materials with swipe to delete
  Widget _buildTableSection(
      String title, 
      List<String> headers, 
      List<Map<String, TextEditingController>> rows, 
      Function(int) onDelete,
      TextEditingController sectionTotalController) {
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
            // Section title with add button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white),
                    onPressed: () {
                      if (title == 'Obreros') _addObreroRow();
                      else if (title == 'Equipos') _addEquipoRow();
                      else if (title == 'Materiales') _addMaterialRow();
                    },
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white54, height: 1),

            // Table headers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
              child: Row(
                children: headers
                    .map((header) => Expanded(
                  child: Text(
                    header,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ))
                    .toList(),
              ),
            ),
            const Divider(color: Colors.white54, height: 1),

            // Table rows with swipe to delete functionality
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rows.length,
              itemBuilder: (context, index) {
                return _buildSwipeableTableRow(
                  title: title,
                  headers: headers,
                  rowData: rows[index],
                  index: index,
                  onDelete: onDelete,
                  rows: rows,
                );
              },
            ),
            const Divider(color: Colors.white54, height: 1),

            // Section total display (read-only)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 35,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 1.5),
                        borderRadius: BorderRadius.circular(5),
                        color: kBackgroundColor.withOpacity(0.8),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        sectionTotalController.text.isEmpty ? '0.00' : sectionTotalController.text,
                        style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build a swipeable table row with delete confirmation
  Widget _buildSwipeableTableRow({
    required String title,
    required List<String> headers,
    required Map<String, TextEditingController> rowData,
    required int index,
    required Function(int) onDelete,
    required List<Map<String, TextEditingController>> rows,
  }) {
    return Dismissible(
      key: Key('$title-$index-${DateTime.now().millisecondsSinceEpoch}'),
      direction: DismissDirection.horizontal,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: kBackgroundColor,
              title: const Text(
                'Delete Row',
                style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
              ),
              content: Text(
                'Are you sure you want to delete this $title row?',
                style: const TextStyle(color: Colors.white70, fontFamily: kFontFamily),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red, fontFamily: kFontFamily),
                  ),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        onDelete(index);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title row deleted'),
            backgroundColor: Colors.red,
          ),
        );
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$title ${index + 1}',
                    style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 14),
                  ),
                ),
                ...headers.sublist(1).map((header) => Expanded(
                  child: Container(
                    height: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: TextField(
                      controller: rowData[header],
                      style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 14),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      onChanged: (value) {
                        if (title == 'Obreros') _updateObrerosTotal();
                        else if (title == 'Equipos') _updateEquiposTotal();
                        else if (title == 'Materiales') _updateMaterialesTotal();
                      },
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                )).toList(),
              ],
            ),
          ),
          if (index < rows.length - 1)
            const Divider(color: Colors.white24, height: 1),
        ],
      ),
    );
  }

  /// Build the APU calculation section with all computed values
  Widget _buildCalculationSection() {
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

              // Labor Calculations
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
              _buildLabeledTextField('Benefits (400%)', _prestacionesController, isReadOnly: true),
              _buildLabeledTextField('Bonus', _bonoController),
              _buildLabeledTextField('Total Labor', _manoDeObraController, isReadOnly: true),
              _buildLabeledTextField('Unit Labor Cost', _unitarioManoDeObraController, isReadOnly: true),

              // Materials Unit Cost
              _buildLabeledTextField('Unit Materials Cost', _unitarioMaterialController, isReadOnly: true),

              // Equipment Unit Cost
              _buildLabeledTextField('Unit Equipment Cost', _unitarioEquipoController, isReadOnly: true),

              // Final Calculations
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
              _buildLabeledTextField('Subtotal', _subtotalController, isReadOnly: true),
              _buildLabeledTextField('15% Administration', _administracionController, isReadOnly: true),
              _buildLabeledTextField('10% Profit/Contingencies', _utilidadController, isReadOnly: true),
              _buildLabeledTextField('APU', _apuController, isReadOnly: true),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // HEADER BAR with logo and action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(kLogoPath, height: 40, width: 40, fit: BoxFit.contain),
                      Row(
                        children: [
                          _buildHeaderButton(Icons.monetization_on, () => print('Money pressed')),
                          _buildHeaderButton(Icons.print, () => print('Print pressed')),
                          _buildHeaderButton(Icons.settings, () => print('Settings pressed')),
                          _buildHeaderButton(Icons.edit, () => print('Edit pressed')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // BASIC INPUT FIELDS
                  _buildLabeledTextField('Name', _nameController),
                  _buildLabeledTextField('Number', _numberController),
                  _buildLabeledTextField('Performance', _performanceController),
                  _buildLabeledTextField('Unit', _unitController),

                  // ACTIVITY DURATION CALCULATOR
                  _buildDurationCalculatorSection(),

                  // RESOURCE TABLE SECTIONS (reordered as per requirements)
                  _buildTableSection('Materials', ['Material', 'UND', 'Cant', 'Precio', 'Total'], _materialesRows, _deleteMaterialRow, _materialesTotalController),
                  _buildTableSection('Equipment', ['Equipo', 'UND', 'Cant', 'Dep', 'Precio', 'Total'], _equiposRows, _deleteEquipoRow, _equiposTotalController),
                  _buildTableSection('Workers', ['Cargo', 'Salario', 'Cant', 'Total'], _obrerosRows, _deleteObreroRow, _obrerosTotalController),

                  // APU CALCULATION SECTION
                  _buildCalculationSection(),

                  const SizedBox(height: 100), // Bottom padding for floating buttons
                ],
              ),
            ),
            // FLOATING ACTION BUTTONS at bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: kBackgroundColor,
                padding: const EdgeInsets.all(15.0),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFloatingButton(Icons.create_new_folder, 'Add Activity', Colors.green, _saveActivity),
                      _buildFloatingButton(Icons.close, 'Clear All', Colors.red, () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build a header button with consistent styling
  Widget _buildHeaderButton(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0),
      child: Container(
        decoration: BoxDecoration(
          color: kButtonColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  /// Build a floating action button with icon and text
  Widget _buildFloatingButton(IconData icon, String text, Color color, VoidCallback onTap) {
    return Flexible(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: const TextStyle(fontFamily: kFontFamily, color: Colors.white, fontSize: 14),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Colors.white, width: 1.5),
          ),
          minimumSize: const Size(0, 50),
        ),
      ),
    );
  }
}
