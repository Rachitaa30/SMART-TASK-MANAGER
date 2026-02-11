import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import 'dart:math';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _isDarkMode = false;
  
  List<Task> get tasks => _tasks;
  bool get isDarkMode => _isDarkMode;

  TaskProvider() {
    _loadTasks();
    _loadTheme();
  }

  Future<void> _loadTasks() async {
    final box = await Hive.openBox<Task>('tasks');
    _tasks = box.values.toList();
    notifyListeners();
  }

  Future<void> _loadTheme() async {
    final box = await Hive.openBox('settings');
    _isDarkMode = box.get('isDarkMode', defaultValue: false);
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final box = await Hive.openBox<Task>('tasks');
    await box.put(task.id, task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    final box = await Hive.openBox<Task>('tasks');
    await box.put(task.id, task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final box = await Hive.openBox<Task>('tasks');
    await box.delete(id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> toggleTaskStatus(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await updateTask(updatedTask);
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final box = await Hive.openBox('settings');
    await box.put('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  List<Task> get pendingTasks => 
      _tasks.where((task) => !task.isCompleted).toList();
  
  List<Task> get completedTasks => 
      _tasks.where((task) => task.isCompleted).toList();
  
  List<Task> get highPriorityTasks => 
      _tasks.where((task) => task.priority == Priority.high && !task.isCompleted).toList();
}