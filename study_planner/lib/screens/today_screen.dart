import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_dialog.dart';

// Screen showing today's tasks
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final StorageService _storageService = StorageService();
  List<Task> _allTasks = [];
  List<Task> _todayTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load tasks from storage and filter for today
  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    
    final tasks = await _storageService.loadTasks();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    setState(() {
      _allTasks = tasks;
      // Filter tasks that are due today
      _todayTasks = tasks.where((task) {
        final taskDate = DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        );
        return taskDate.isAtSameMomentAs(today);
      }).toList();
      _isLoading = false;
    });
  }

  // Show dialog to create new task
  Future<void> _addTask() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (context) => const TaskFormDialog(),
    );

    if (task != null) {
      _allTasks.add(task);
      await _storageService.saveTasks(_allTasks);
      _loadTasks();
    }
  }

  // Show dialog to edit task
  Future<void> _editTask(Task task) async {
    final updatedTask = await showDialog<Task>(
      context: context,
      builder: (context) => TaskFormDialog(task: task),
    );

    if (updatedTask != null) {
      final index = _allTasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _allTasks[index] = updatedTask;
        await _storageService.saveTasks(_allTasks);
        _loadTasks();
      }
    }
  }

  // Delete task with confirmation
  Future<void> _deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _allTasks.removeWhere((t) => t.id == task.id);
      await _storageService.saveTasks(_allTasks);
      _loadTasks();
    }
  }

  // Toggle whether task is completed
  Future<void> _toggleComplete(Task task) async {
    final index = _allTasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _allTasks[index] = task.copyWith(isCompleted: !task.isCompleted);
      await _storageService.saveTasks(_allTasks);
      _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Date header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Row(
                    children: [
                      const Icon(Icons.today, color: Color(0xFF1A237E)),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('EEEE, MMMM d').format(DateTime.now()),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // List of tasks
                Expanded(
                  child: _todayTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_alt,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No tasks for today',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _todayTasks.length,
                          itemBuilder: (context, index) {
                            final task = _todayTasks[index];
                            return TaskCard(
                              task: task,
                              onTap: () => _editTask(task),
                              onDelete: () => _deleteTask(task),
                              onToggleComplete: () => _toggleComplete(task),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}