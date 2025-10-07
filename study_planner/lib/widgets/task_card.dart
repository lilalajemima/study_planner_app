import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

// Widget to display a single task
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleComplete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onDelete,
    this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        // Checkbox to mark task complete
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) => onToggleComplete?.call(),
          shape: const CircleBorder(),
        ),
        
        // Task title
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            // Strike through if completed
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        
        // Description and date info
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(task.description),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(task.dueDate),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                // Show reminder time if set
                if (task.reminderTime != null) ...[
                  const SizedBox(width: 16),
                  const Icon(Icons.alarm, size: 14, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('h:mm a').format(task.reminderTime!),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ],
        ),
        
        // Delete button
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }
}