// lib/widgets/activity_list_frame.dart
import 'package:flutter/material.dart';
import '../constants.dart';
import '../screens/activity_detail_screen.dart';
import '../models/activity_model.dart';

/// ActivityListFrame Widget
/// 
/// A comprehensive activity management interface that displays and manages
/// construction project activities (partidas) with full CRUD operations.
/// 

class ActivityListFrame extends StatefulWidget {
  final Function(Activity) onActivityAdded; // Callback when new activity is created
  final List<Activity> activities;          // List of activities to display

  const ActivityListFrame({
    super.key,
    required this.onActivityAdded,
    required this.activities,
  });

  @override
  State<ActivityListFrame> createState() => _ActivityListFrameState();
}

class _ActivityListFrameState extends State<ActivityListFrame> {
  /// Deletes a single activity at the specified index
  /// 
  /// Removes the activity from the list and updates the UI
  /// Note: This is called after swipe-to-delete confirmation
  void _deleteActivity(int index) {
    setState(() {
      widget.activities.removeAt(index);
    });
  }

  /// Deletes all activities with confirmation dialog
  /// 
  /// Clears the entire activities list after user confirmation
  /// Disabled when no activities exist
  void _deleteAllActivities() {
    setState(() {
      widget.activities.clear();
    });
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
          children: <Widget>[
            // HEADER SECTION: "Partidas" title
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: kButtonColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: const Center(
                child: Text(
                  'Partidas', // "Activities" or "Items"
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // LIST CONTROLS SECTION: Headers and action buttons
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: <Widget>[
                  // Column Headers: Number and Name with sort indicator
                  const Expanded(
                    child: Row(
                      children: <Widget>[
                        Text(
                          '# |', // Number column header
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Nombre', // "Name"
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Icon(Icons.arrow_downward, color: Colors.white, size: 16), // Sort indicator
                      ],
                    ),
                  ),

                  // Add Button (Green Folder Icon) - Creates new activity
                  _buildControlIcon(
                    icon: Icons.create_new_folder,
                    color: Colors.green,
                    onPressed: () {
                      // Navigate to ActivityDetailScreen for creating new activity
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ActivityDetailScreen(
                            onSave: widget.onActivityAdded,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),

                  // Delete All Button (Red X Icon) - Clears all activities
                  _buildControlIcon(
                    icon: Icons.close,
                    color: Colors.red,
                    onPressed: widget.activities.isEmpty ? null : _deleteAllActivities, // Disable when empty
                  ),
                ],
              ),
            ),

            // ACTIVITIES LIST SECTION: Dynamic list of activities or empty state
            if (widget.activities.isEmpty)
              // EMPTY STATE: Guidance when no activities exist
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'No hay partidas guardadas. Presiona el botón + para agregar una.',
                  style: TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center,
                ),
              )
            else
              // ACTIVITIES LIST: Scrollable list of activity items
              ListView.builder(
                shrinkWrap: true, // Important for nested scrolling
                physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
                itemCount: widget.activities.length,
                itemBuilder: (context, index) {
                  final activity = widget.activities[index];
                  return _buildActivityItem(activity, index);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Builds an individual activity list item with swipe-to-delete functionality
  /// 
  /// Each activity item displays:
  /// • Activity number and name
  /// • APU (Activity Unit Price)
  /// • Cost breakdown (Materials, Equipment, Labor)
  /// • Swipe gestures for deletion with confirmation
  Widget _buildActivityItem(Activity activity, int index) {
    return Dismissible(
      // Unique key based on creation timestamp for proper list management
      key: Key('activity-${activity.createdAt.millisecondsSinceEpoch}'),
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
                'Eliminar Partida', // "Delete Activity"
                style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
              ),
              content: Text(
                '¿Estás seguro de que quieres eliminar la partida "${activity.name}"?',
                style: const TextStyle(color: Colors.white70, fontFamily: kFontFamily),
              ),
              actions: [
                // Cancel button - keeps the activity
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text(
                    'Cancelar', // "Cancel"
                    style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                  ),
                ),
                // Delete confirmation button - removes the activity
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    'Eliminar', // "Delete"
                    style: TextStyle(color: Colors.red, fontFamily: kFontFamily),
                  ),
                ),
              ],
            );
          },
        );
      },
      
      // Called when user confirms deletion
      onDismissed: (direction) {
        _deleteActivity(index);
        // Show confirmation snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Partida "${activity.name}" eliminada'), // "Activity deleted"
            backgroundColor: Colors.red,
          ),
        );
      },
      
      // The actual activity item content
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kButtonColor.withOpacity(0.5), // Semi-transparent background
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30), // Subtle border
        ),
        child: Row(
          children: [
            // Activity number (index + 1 for 1-based numbering)
            Text(
              '${index + 1} |',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(width: 10),
            
            // Activity details column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Activity name - primary identifier
                  Text(
                    activity.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  // Activity number and APU (Activity Unit Price)
                  Text(
                    'N°: ${activity.number} | APU: \$${activity.apu.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  
                  // Cost breakdown across three categories
                  Text(
                    'Materiales: \$${activity.materialesTotal.toStringAsFixed(2)} | ' // Materials cost
                    'Equipos: \$${activity.equiposTotal.toStringAsFixed(2)} | '     // Equipment cost
                    'Obreros: \$${activity.obrerosTotal.toStringAsFixed(2)}',       // Labor cost
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a control icon button for list actions
  /// 
  /// Used for both Add (green folder) and Delete All (red X) buttons
  /// Provides consistent styling and interaction behavior
  Widget _buildControlIcon({required IconData icon, required Color color, VoidCallback? onPressed}) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, // White background for contrast
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.all(5.0),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}