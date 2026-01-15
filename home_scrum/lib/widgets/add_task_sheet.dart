import 'package:flutter/material.dart';

class AddTaskSheet extends StatefulWidget {
  final Function(String name, int points) onAddTask;

  const AddTaskSheet({super.key, required this.onAddTask});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _nameController = TextEditingController();
  int _selectedPoints = 1;
  final List<int> _pointOptions = [1, 2, 3, 5, 8, 13];

  bool get _isFormValid => _nameController.text.trim().isNotEmpty;

  Color _getPointColor(int points) {
    switch (points) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lime;
      case 3:
        return Colors.yellow.shade700;
      case 5:
        return Colors.orange;
      case 8:
        return Colors.red;
      case 13:
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'New Task',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Task Name',
              border: OutlineInputBorder(),
              hintText: 'e.g., Wash the dishes',
            ),
            autofocus: true,
            onChanged: (_) {
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Story Points',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            children: _pointOptions.map((points) {
              final isSelected = _selectedPoints == points;
              final color = _getPointColor(points);
              final isLightColor = [2, 3].contains(points);
              return ChoiceChip(
                label: Text(
                  points.toString(),
                  style: TextStyle(
                    color: isSelected
                        ? (isLightColor ? Colors.black : Colors.white)
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                selected: isSelected,
                selectedColor: color,
                backgroundColor: color.withOpacity(0.2),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedPoints = points;
                    });
                  }
                },
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isFormValid
                ? () {
                    widget.onAddTask(_nameController.text.trim(), _selectedPoints);
                    Navigator.pop(context);
                  }
                : null,
            child: const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text('Add Task'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
