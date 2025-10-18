import 'package:flutter/material.dart';
import '../constants.dart';
import '../screens/activity_detail_screen.dart';
import '../models/activity_model.dart';

class ActivityListFrame extends StatefulWidget {
  final Function(Activity) onActivityAdded;
  final List<Activity> activities;

  const ActivityListFrame({
    super.key,
    required this.onActivityAdded,
    required this.activities,
  });

  @override
  State<ActivityListFrame> createState() => _ActivityListFrameState();
}

class _ActivityListFrameState extends State<ActivityListFrame> {
  void _deleteActivity(int index) {
    setState(() {
      widget.activities.removeAt(index);
    });
  }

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
            // HEADER: Partidas
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: kButtonColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: const Center(
                child: Text(
                  'Partidas',
                  style: TextStyle(
                    fontFamily: kFontFamily,
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // LIST CONTROLS
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: <Widget>[
                  // Column Headers
                  const Expanded(
                    child: Row(
                      children: <Widget>[
                        Text(
                          '# |',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Nombre',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Icon(Icons.arrow_downward, color: Colors.white, size: 16),
                      ],
                    ),
                  ),

                  // Add Button (Green Folder)
                  _buildControlIcon(
                    icon: Icons.create_new_folder,
                    color: Colors.green,
                    onPressed: () {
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

                  // Delete Button (Red X)
                  _buildControlIcon(
                    icon: Icons.close,
                    color: Colors.red,
                    onPressed: widget.activities.isEmpty ? null : _deleteAllActivities,
                  ),
                ],
              ),
            ),

            // ACTIVITIES LIST
            if (widget.activities.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 15.0),
                child: Text(
                  'No hay partidas guardadas. Presiona el botón + para agregar una.',
                  style: TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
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

  Widget _buildActivityItem(Activity activity, int index) {
    return Dismissible(
      key: Key('activity-${activity.createdAt.millisecondsSinceEpoch}'),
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
                'Eliminar Partida',
                style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
              ),
              content: Text(
                '¿Estás seguro de que quieres eliminar la partida "${activity.name}"?',
                style: const TextStyle(color: Colors.white70, fontFamily: kFontFamily),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white, fontFamily: kFontFamily),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    'Eliminar',
                    style: TextStyle(color: Colors.red, fontFamily: kFontFamily),
                  ),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        _deleteActivity(index);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Partida "${activity.name}" eliminada'),
            backgroundColor: Colors.red,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kButtonColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30),
        ),
        child: Row(
          children: [
            Text(
              '${index + 1} |',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'N°: ${activity.number} | APU: \$${activity.apu.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    'Materiales: \$${activity.materialesTotal.toStringAsFixed(2)} | '
                    'Equipos: \$${activity.equiposTotal.toStringAsFixed(2)} | '
                    'Obreros: \$${activity.obrerosTotal.toStringAsFixed(2)}',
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

  Widget _buildControlIcon({required IconData icon, required Color color, VoidCallback? onPressed}) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.all(5.0),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}