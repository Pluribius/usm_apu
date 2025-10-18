import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Add this import for keyboard handling
import '../constants.dart';
import '../models/activity_model.dart';
import '../widgets/activity_header_widget.dart';
import '../widgets/resource_table_widget.dart';
import '../widgets/activity_duration_calculator.dart';
import '../widgets/apu_calculations_widget.dart';
import '../widgets/app_buttons_widget.dart';

class ActivityDetailScreen extends StatefulWidget {
  final Function(Activity)? onSave;

  const ActivityDetailScreen({super.key, this.onSave});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  // Controllers for header fields (basic activity information)
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _performanceController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _bonoController = TextEditingController();

  // Duration calculator controllers
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _workersController = TextEditingController();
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

  // Focus node to handle keyboard events
  final FocusNode _mainFocusNode = FocusNode();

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
    
    // Request focus after build to prevent keyboard issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mainFocusNode.hasFocus) {
        _mainFocusNode.unfocus();
      }
    });
  }

  @override
  void dispose() {
    // Clean up focus node first
    _mainFocusNode.dispose();
    
    // Dispose all controllers to prevent memory leaks
    _nameController.dispose();
    _numberController.dispose();
    _performanceController.dispose();
    _unitController.dispose();
    _bonoController.dispose();
    
    // Dispose duration calculator controllers
    _quantityController.dispose();
    _workersController.dispose();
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

  /// Get current activity with current form values
  Activity get _currentActivity {
    return Activity(
      name: _nameController.text,
      number: _numberController.text,
      rendimiento: _performanceController.text,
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
      createdAt: DateTime.now(),
      quantity: _parseDouble(_quantityController.text),
      workers: _parseDouble(_workersController.text),
      dailyHours: _parseDouble(_dailyHoursController.text),
    );
  }

  /// Handle activity updates from duration calculator
  void _onActivityUpdated(Activity updatedActivity) {
    // Update the quantity controller if needed
    if (_quantityController.text != updatedActivity.quantity.toStringAsFixed(2)) {
      _quantityController.text = updatedActivity.quantity.toStringAsFixed(2);
    }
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
    if (text.isEmpty) return 0.0;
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

    // Use the current activity which includes all updated values from duration calculator
    final activityToSave = _currentActivity;

    widget.onSave?.call(activityToSave);
    Navigator.of(context).pop();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Activity saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _mainFocusNode,
      onKey: (node, event) {
        // Handle key events to prevent duplicate key errors
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Header with logo and buttons
                    _buildAppHeader(),
                    const SizedBox(height: 20),

                    // Basic input fields
                    ActivityHeaderWidget(
                      nameController: _nameController,
                      numberController: _numberController,
                      performanceController: _performanceController,
                      unitController: _unitController,
                    ),

                    // Resource tables
                    ResourceTableWidget(
                      title: 'Materials',
                      headers: ['Material', 'UND', 'Cant', 'Precio', 'Total'],
                      rows: _materialesRows,
                      onDelete: _deleteMaterialRow,
                      onAdd: _addMaterialRow,
                      sectionTotalController: _materialesTotalController,
                      onDataChanged: _updateMaterialesTotal,
                      performance: double.tryParse(_performanceController.text) ?? 0.0,
                    ),

                    ResourceTableWidget(
                      title: 'Equipment',
                      headers: ['Equipo', 'UND', 'Cant', 'Dep', 'Precio', 'Total'],
                      rows: _equiposRows,
                      onDelete: _deleteEquipoRow,
                      onAdd: _addEquipoRow,
                      sectionTotalController: _equiposTotalController,
                      onDataChanged: _updateEquiposTotal,
                      performance: double.tryParse(_performanceController.text) ?? 0.0,
                    ),

                    ResourceTableWidget(
                      title: 'Workers',
                      headers: ['Cargo', 'Salario', 'Cant', 'Total'],
                      rows: _obrerosRows,
                      onDelete: _deleteObreroRow,
                      onAdd: _addObreroRow,
                      sectionTotalController: _obrerosTotalController,
                      onDataChanged: _updateObrerosTotal,
                      performance: double.tryParse(_performanceController.text) ?? 0.0,
                    ),

                    // APU calculations
                    APUCalculationsWidget(
                      prestacionesController: _prestacionesController,
                      bonoController: _bonoController,
                      manoDeObraController: _manoDeObraController,
                      unitarioManoDeObraController: _unitarioManoDeObraController,
                      unitarioMaterialController: _unitarioMaterialController,
                      unitarioEquipoController: _unitarioEquipoController,
                      subtotalController: _subtotalController,
                      administracionController: _administracionController,
                      utilidadController: _utilidadController,
                      apuController: _apuController,
                    ),

                    // Enhanced Activity Duration Calculator - MOVED UP for better UX
                    ActivityDurationCalculator(
                      activity: _currentActivity,
                      onActivityUpdated: _onActivityUpdated,
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
              // Floating buttons
              _buildFloatingButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(kLogoPath, height: 40, width: 40, fit: BoxFit.contain),
        Row(
          children: [
            AppButtons.buildHeaderButton(Icons.monetization_on, () => print('Money pressed')),
            AppButtons.buildHeaderButton(Icons.print, () => print('Print pressed')),
            AppButtons.buildHeaderButton(Icons.settings, () => print('Settings pressed')),
            AppButtons.buildHeaderButton(Icons.edit, () => print('Edit pressed')),
          ],
        ),
      ],
    );
  }

  Widget _buildFloatingButtons() {
    return Positioned(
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
              AppButtons.buildFloatingButton(Icons.create_new_folder, 'Add Activity', Colors.green, _saveActivity),
              AppButtons.buildFloatingButton(Icons.close, 'Clear All', Colors.red, () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}
