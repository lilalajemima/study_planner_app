import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

/// Service class for handling local data  using SharedPreferences ( meaning that you will be able to get your data even after closing the app)
/// Manages CRUD operations for task data with JSON serialization
class StorageService {
  static const String _tasksKey = 'tasks'; // This is the key for storing tasks in SharedPreferences

  /// Saves entire list of tasks to local storage
  /// Converts tasks to JSON format before saving
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_tasksKey, jsonEncode(tasksJson));
  }

  /// Loads all  the previously saved tasks from local storage
  /// Returns empty list if no tasks exist
  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksString = prefs.getString(_tasksKey);

    if (tasksString == null || tasksString.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(tasksString);
    return decoded.map((json) => Task.fromJson(json)).toList();
  }

  /// Adds a single task to storage by loading current list, appending, and then saving
  Future<void> addTask(Task task) async {
    final tasks = await loadTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  /// Deletes a task by ID from storage
  Future<void> deleteTask(String id) async {
    final tasks = await loadTasks();
    tasks.removeWhere((t) => t.id == id);
    await saveTasks(tasks);
  }

  /// Updates an existing task in storage
  /// Used for marking tasks complete/incomplete
  Future<void> updateTask(Task task) async {
    final tasks = await loadTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await saveTasks(tasks);
    }
  }

  /// Retrieves tasks for a specific date
  /// Filters tasks by year, month, and day for date-specific queries (like in calendar view)
  Future<List<Task>> getTasksByDate(DateTime date) async {
    final tasks = await loadTasks();
    return tasks.where((task) {
      return task.dueDate.year == date.year &&
             task.dueDate.month == date.month &&
             task.dueDate.day == date.day;
    }).toList();
  }
}