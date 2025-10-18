// lib/widgets/resource_table_widget.dart
import 'package:flutter/material.dart';
import '../constants.dart';

/// ResourceTableWidget
/// 
/// A reusable, interactive table component for managing resource data with:
/// - Dynamic rows with text input fields
/// - Swipe-to-delete functionality with confirmation
/// - Real-time data validation and calculations
/// - Automatic total calculation and display
/// - Customizable headers and data structure
/// 
/// This widget is designed for financial/resource tracking applications where
/// users need to input numeric data across multiple categories and see running totals.
/// 
/// Features:
/// • Add new rows with the '+' button
/// • Swipe left/right to delete rows with confirmation dialog
/// • Real-time data updates with callback notifications
/// • Read-only total fields that auto-calculate
/// • Responsive design with consistent styling
/// • Input validation for numeric data
/// 
/// Typical usage: Material costs, equipment expenses, labor hours, etc.
class ResourceTableWidget extends StatefulWidget {
  final String title; // Section title (e.g., "Materiales", "Equipos")
  final List<String> headers; // Column headers (e.g., ["Descripción", "Cantidad", "Precio", "Total"])
  final List<Map<String, TextEditingController>> rows; // Row data with text controllers
  final Function(int) onDelete; // Callback when a row is deleted (receives index)
  final Function() onAdd; // Callback to add a new row
  final TextEditingController sectionTotalController; // Controller for section total display
  final Function() onDataChanged; // Callback when any data in the table changes
  final double performance; // NEW: Performance value for unit price calculation

  const ResourceTableWidget({
    super.key,
    required this.title,
    required this.headers,
    required this.rows,
    required this.onDelete,
    required this.onAdd,
    required this.sectionTotalController,
    required this.onDataChanged,
    required this.performance, // NEW: Required performance parameter
  });

  @override
  State<ResourceTableWidget> createState() => _ResourceTableWidgetState();
}

class _ResourceTableWidgetState extends State<ResourceTableWidget> {
  // NEW: Controller for unit price display
  late TextEditingController _unitPriceController;

  @override
  void initState() {
    super.initState();
    _unitPriceController = TextEditingController();
    _updateUnitPrice(); // Initialize unit price
  }

  @override
  void didUpdateWidget(ResourceTableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update unit price when performance changes
    if (oldWidget.performance != widget.performance) {
      _updateUnitPrice();
    }
  }

  @override
  void dispose() {
    _unitPriceController.dispose();
    super.dispose();
  }

  // NEW: Calculate and update unit price
  void _updateUnitPrice() {
    final totalText = widget.sectionTotalController.text;
    if (totalText.isNotEmpty) {
      final total = double.tryParse(totalText) ?? 0.0;
      final unitPrice = widget.performance > 0 ? total / widget.performance : 0.0;
      _unitPriceController.text = unitPrice.toStringAsFixed(2);
    } else {
      _unitPriceController.text = '0.00';
    }
  }

  // NEW: Force update totals and unit price
  void _forceUpdateTotals() {
    widget.onDataChanged(); // Trigger parent calculation
    _updateUnitPrice(); // Update unit price
   
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: kButtonColor, // Primary container color from constants
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 1.5), // White border for contrast
        ),
        child: Column(
          children: [
            // Section title with add button
            _buildSectionHeader(),
            const Divider(color: Colors.white54, height: 1),

            // Table headers
            _buildTableHeaders(),
            const Divider(color: Colors.white54, height: 1),

            // Table rows with swipe-to-delete functionality
            _buildTableRows(),
            const Divider(color: Colors.white54, height: 1),

            // Section total display
            _buildSectionTotal(),

            // NEW: Unit price display
            _buildUnitPrice(),
          ],
        ),
      ),
    );
  }

  /// Builds the section header with title and add button
  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Section title
          Text(
            widget.title,
            style: const TextStyle(
              fontFamily: kFontFamily,
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Add new row button
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              widget.onAdd();
              // Force update after adding new row
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _forceUpdateTotals();
              });
            },
            tooltip: 'Add new ${widget.title} row',
          ),
        ],
      ),
    );
  }

  /// Builds the table header row with column titles
  Widget _buildTableHeaders() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
      child: Row(
        children: widget.headers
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
    );
  }

  /// Builds the scrollable list of table rows
  Widget _buildTableRows() {
    return ListView.builder(
      shrinkWrap: true, // Important for nested scrolling
      physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
      itemCount: widget.rows.length,
      itemBuilder: (context, index) {
        return _buildSwipeableTableRow(index);
      },
    );
  }

  /// Builds the section total display at the bottom of the table
  Widget _buildSectionTotal() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // "Total:" label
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
          // Total value display (read-only)
          Expanded(
            child: Container(
              height: 35,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5),
                color: kBackgroundColor.withOpacity(0.8), // Slightly transparent background
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                // Display "0.00" if total is empty, otherwise show the calculated total
                widget.sectionTotalController.text.isEmpty ? '0.00' : widget.sectionTotalController.text,
                style: const TextStyle(
                  fontFamily: kFontFamily, 
                  color: Colors.white, 
                  fontSize: 16
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// NEW: Builds the unit price display below the total
  Widget _buildUnitPrice() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // "Precio Unitario:" label
          const Text(
            'Precio Unitario:',
            style: TextStyle(
              fontFamily: kFontFamily,
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          // Unit price value display (read-only)
          Expanded(
            child: Container(
              height: 35,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(5),
                color: kBackgroundColor.withOpacity(0.8), // Slightly transparent background
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                _unitPriceController.text.isEmpty ? '0.00' : _unitPriceController.text,
                style: const TextStyle(
                  fontFamily: kFontFamily, 
                  color: Colors.white, 
                  fontSize: 16
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

/// Builds an individual table row with swipe-to-delete functionality
/// Each row contains:
/// - Editable row label (e.g., "Material 1", "Equipo 1")
/// - Editable text fields for data input
/// - Read-only total field (auto-calculated)
Widget _buildSwipeableTableRow(int index) {
  final rowData = widget.rows[index];
  
  // Get the actual controller keys from the row data
  // Typically: [description, quantity, price, total] or similar
  final controllerKeys = rowData.keys.toList();
  
  return Dismissible(
    // Unique key for each row to ensure proper Dismissible behavior
    key: Key('${widget.title}-$index-${DateTime.now().millisecondsSinceEpoch}'),
    direction: DismissDirection.horizontal, // Allow both left and right swipe
    
    // Red background that appears when swiping left
    background: Container(
      color: Colors.red,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 20),
      child: const Icon(Icons.delete, color: Colors.white, size: 30),
    ),
    
    // Red background that appears when swiping right
    secondaryBackground: Container(
      color: Colors.red,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete, color: Colors.white, size: 30),
    ),
    
    // Show confirmation dialog before deleting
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
              'Are you sure you want to delete this ${widget.title} row?',
              style: const TextStyle(color: Colors.white70, fontFamily: kFontFamily),
            ),
            actions: [
              // Cancel button
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                ),
              ),
              // Delete confirmation button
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
    
    // Call the parent's delete callback when dismissed
    onDismissed: (direction) {
      widget.onDelete(index);
      // Force update totals after deletion
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _forceUpdateTotals();
      });
    },
    
    // The actual row content
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            children: [
              // UPDATED: First column - Editable Row label (Material 1, Equipo 1, etc.)
              Expanded(
                child: Container(
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1), // Subtle background
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.white30), // Light border
                  ),
                  child: TextField(
                    controller: rowData[controllerKeys[0]], // Use the first controller for description
                    style: const TextStyle(
                      fontFamily: kFontFamily, 
                      color: Colors.white, 
                      fontSize: 14
                    ),
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.zero, // Remove default padding
                      isDense: true, // Make field more compact
                      border: InputBorder.none, // Remove default underline
                      hintText: 'Descripción',
                      hintStyle: TextStyle(color: Colors.white54),
                    ),
                    onChanged: (value) {
                      // Force update when description changes (in case it affects calculations)
                      _forceUpdateTotals();
                    },
                  ),
                ),
              ),
              
              // Data columns - skip the first key (description field) since we used it above
              // and create editable text fields for each data column
              ...controllerKeys.sublist(1).map((key) => Expanded(
                child: Container(
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1), // Subtle background
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.white30), // Light border
                  ),
                  child: TextField(
                    controller: rowData[key],
                    style: const TextStyle(
                      fontFamily: kFontFamily, 
                      color: Colors.white, 
                      fontSize: 14
                    ),
                    textAlign: TextAlign.center,
                    // Only allow numbers for data fields, disable for total field
                    keyboardType: key.toLowerCase().contains('total') 
                        ? TextInputType.none 
                        : TextInputType.numberWithOptions(decimal: true),
                    readOnly: key.toLowerCase().contains('total'), // Make Total field read-only (auto-calculated)
                    onChanged: (value) {
                      // FORCE UPDATE: Immediately update totals and unit price for any data change
                      if (!key.toLowerCase().contains('total')) {
                        _forceUpdateTotals();
                      }
                    },
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.zero, // Remove default padding
                      isDense: true, // Make field more compact
                      border: InputBorder.none, // Remove default underline
                      hintText: key.toLowerCase().contains('total') ? '0.00' : '0',
                      hintStyle: const TextStyle(color: Colors.white54),
                    ),
                  ),
                ),
              )).toList(),
            ],
          ),
        ),
        
        // Add divider between rows (except after the last row)
        if (index < widget.rows.length - 1)
          const Divider(color: Colors.white24, height: 1),
      ],
    ),
  );
}}