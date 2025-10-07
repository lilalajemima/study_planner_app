import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

// Handles saving and loading tasks using SharedPreferences
class StorageService {
  static const String _tasksKey = 'tasks';
  static const String _remindersEnabledKey = 'reminders_enabled';

  // Save tasks list to local storage
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert each task to JSON
    final tasksJson = tasks.map((task) => task.toJson()).toList();
    
    // Convert the whole list to a string
    final tasksString = jsonEncode(tasksJson);
    
    // Save the string
    await prefs.setString(_tasksKey, tasksString);
  }

  // Load tasks from local storage
  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksString = prefs.getString(_tasksKey);
    
    // If nothing saved yet, return empty list
    if (tasksString == null) {
      return [];
    }

    // Parse the JSON string back to a list
    final List<dynamic> tasksJson = jsonDecode(tasksString);
    
    // Convert each JSON object back to a Task
    return tasksJson.map((json) => Task.fromJson(json)).toList();
  }

  // Save whether reminders are on or off
  Future<void> saveReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remindersEnabledKey, enabled);
  }

  // Check if reminders are enabled
  Future<bool> loadReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_remindersEnabledKey) ?? true;
  }

  // Clear everything (for testing)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}