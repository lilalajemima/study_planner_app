import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../widgets/task_dialog.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final StorageService storage = StorageService();
  List<Task> todayTasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTodayTasks();
  }

  Future<void> loadTodayTasks() async {
    setState(() {
      isLoading = true;
    });

    final today = DateTime.now();
    final tasks = await storage.getTasksByDate(today);

    setState(() {
      todayTasks = tasks;
      isLoading = false;
    });
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => TaskDialog(
        onSave: (task) async {
          await storage.addTask(task);
          loadTodayTasks();
        },
      ),
    );
  }

  void toggleComplete(Task task) async {
    task.isCompleted = !task.isCompleted;
    await storage.updateTask(task);
    loadTodayTasks();
  }

  void deleteTask(String id) async {
    await storage.deleteTask(id);
    loadTodayTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Tasks"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3A6444)))
          : todayTasks.isEmpty
          ? buildEmptyState()
          : buildTaskList(),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3A6444).withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(48.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A6444).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.task_alt,
                  size: 64,
                  color: Color(0xFF3A6444),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "No tasks for today!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14342B),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Tap the + button to add a new task",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTaskList() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView.builder(
        itemCount: todayTasks.length,
        itemBuilder: (context, index) {
          final task = todayTasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (value) => toggleComplete(task),
                activeColor: const Color(0xFF60935D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: task.isCompleted ? Colors.grey : const Color(0xFF14342B),
                ),
              ),
              subtitle: task.description != null
                  ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  task.description!,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              )
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Colors.red[400],
                onPressed: () => _confirmDelete(task.id),
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              deleteTask(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}