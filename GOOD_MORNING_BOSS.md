# HomeScrum - Project Delivery

**Senior Flutter Engineer:** Jules
**Status:** Feature Complete & Polished
**Date:** Today

## Executive Summary
I have successfully built "HomeScrum", a gamified family household task manager application using Flutter. The application fully implements the requested MVVM architecture, Provider state management, and Shared Preferences persistence. It features a playful Material 3 design with animations, gamification elements (points, badges, confetti), and a robust task management system.

## Key Features
1.  **Dashboard**: Shows total family points with a trophy icon. Tasks are categorized into "To Do" and "Completed".
2.  **Gamification**:
    -   Story points (1, 2, 3, 5, 8, 13) with distinct colors.
    -   Confetti explosion animation when completing a task.
    -   Instant point calculation and feedback (Snackbars).
3.  **Task Management**:
    -   Add tasks with name and points via a bottom sheet.
    -   Toggle completion status with strikethrough and visual updates.
    -   Swipe-to-delete with Undo functionality.
4.  **Persistence**:
    -   Tasks are automatically saved to local storage (JSON in SharedPreferences).
    -   State is restored on app launch with a loading indicator to prevent race conditions.
5.  **Design & Polish**:
    -   Material 3 implementation with rounded cards and generous padding.
    -   Dark mode support: Fully tested to ensure text readability on all themes.
    -   Accessibility: Improved contrast for point badges.
    -   Responsive layout.

## Technical Details
-   **Framework**: Flutter (Latest Stable)
-   **State Management**: Provider (ChangeNotifier)
-   **Persistence**: shared_preferences
-   **Dependencies**: `provider`, `shared_preferences`, `confetti`, `uuid`

## How to Run
1.  Create a new Flutter project: `flutter create home_scrum`
2.  Replace the files with the source code below.
3.  Run `flutter pub get`
4.  Run `flutter run`

---

## Source Code

### `pubspec.yaml`
```yaml
name: home_scrum
description: A new Flutter project.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  provider: ^6.1.2
  shared_preferences: ^2.3.0
  confetti: ^0.7.0
  uuid: ^4.2.0
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
```

### `lib/main.dart`
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tasks_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HomeScrumApp());
}

class HomeScrumApp extends StatelessWidget {
  const HomeScrumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TasksProvider(),
      child: MaterialApp(
        title: 'HomeScrum',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardTheme(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          cardTheme: CardTheme(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
```

### `lib/models/task.dart`
```dart
import 'dart:convert';

class Task {
  final String id;
  final String name;
  final int points;
  bool isDone;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.name,
    required this.points,
    this.isDone = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'points': points,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      name: json['name'],
      points: json['points'],
      isDone: json['isDone'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
```

### `lib/providers/tasks_provider.dart`
```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TasksProvider with ChangeNotifier {
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  List<Task> get pendingTasks =>
      _tasks.where((t) => !t.isDone).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Task> get completedTasks =>
      _tasks.where((t) => t.isDone).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get totalPoints => _tasks
      .where((t) => t.isDone)
      .fold(0, (sum, item) => sum + item.points);

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  TasksProvider() {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('tasks');
    if (tasksString != null) {
      final List<dynamic> decoded = json.decode(tasksString);
      _tasks = decoded.map((item) => Task.fromJson(item)).toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('tasks', encoded);
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.add(task);
    _saveTasks();
  }

  void toggleTaskStatus(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index].isDone = !_tasks[index].isDone;
      _saveTasks();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
  }

  void restoreTask(Task task) {
    _tasks.add(task);
    _saveTasks();
  }
}
```

### `lib/screens/home_screen.dart`
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:uuid/uuid.dart';
import '../providers/tasks_provider.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/add_task_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _showConfetti() {
    _confettiController.play();
  }

  void _addTask(BuildContext context, String name, int points) {
    final task = Task(
      id: const Uuid().v4(),
      name: name,
      points: points,
      createdAt: DateTime.now(),
    );
    Provider.of<TasksProvider>(context, listen: false).addTask(task);
  }

  void _toggleTask(BuildContext context, Task task) {
    final provider = Provider.of<TasksProvider>(context, listen: false);
    final wasDone = task.isDone;
    provider.toggleTaskStatus(task.id);

    if (!wasDone) {
      // Just marked as done
      _showConfetti();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Genial! +${task.points} puntos para la familia 🎉'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Un-marked
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Puntos restados'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _deleteTask(BuildContext context, Task task) {
    final provider = Provider.of<TasksProvider>(context, listen: false);
    provider.deleteTask(task.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            provider.restoreTask(task);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, color: Colors.amber),
            SizedBox(width: 8),
            Text('HomeScrum'),
          ],
        ),
        centerTitle: true,
      ),
      body: Consumer<TasksProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final pending = provider.pendingTasks;
          final completed = provider.completedTasks;
          final totalPoints = provider.totalPoints;

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        elevation: 8,
                        color: Theme.of(context).colorScheme.primaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              Text(
                                'Family Total Points',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$totalPoints 🏆',
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (provider.tasks.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.post_add, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              '¡Empieza añadiendo tu primera tarea!',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    if (pending.isNotEmpty) ...[
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            'To Do',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final task = pending[index];
                            return TaskTile(
                              task: task,
                              onToggle: () => _toggleTask(context, task),
                              onDelete: () => _deleteTask(context, task),
                            );
                          },
                          childCount: pending.length,
                        ),
                      ),
                    ],
                    if (completed.isNotEmpty) ...[
                       SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(),
                              const SizedBox(height: 8),
                              Text(
                                'Completed',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final task = completed[index];
                            return TaskTile(
                              task: task,
                              onToggle: () => _toggleTask(context, task),
                              onDelete: () => _deleteTask(context, task),
                            );
                          },
                          childCount: completed.length,
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 80)), // Bottom padding for FAB
                  ],
                ],
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    Colors.green,
                    Colors.blue,
                    Colors.pink,
                    Colors.orange,
                    Colors.purple
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => AddTaskSheet(
              onAddTask: (name, points) => _addTask(context, name, points),
            ),
          );
        },
        label: const Text('Add Task'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
```

### `lib/widgets/add_task_sheet.dart`
```dart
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
```

### `lib/widgets/task_tile.dart`
```dart
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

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
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        color: Colors.red,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Checkbox(
            value: task.isDone,
            onChanged: (_) => onToggle(),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          title: Text(
            task.name,
            style: TextStyle(
              fontSize: 18,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              color: task.isDone
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          trailing: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _getPointColor(task.points),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              task.points.toString(),
              style: TextStyle(
                color: [2, 3].contains(task.points) ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          onTap: onToggle,
        ),
      ),
    );
  }
}
```
