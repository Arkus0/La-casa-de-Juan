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
