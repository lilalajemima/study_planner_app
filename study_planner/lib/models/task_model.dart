/// Data model representing a task in the Study Planner app
/// Defines the structure and serialization/deserialization for task data
class Task {
  String id; // Unique identifier for the task
  String title; // Task title (required)
  String? description; // Task description (optional)
  DateTime dueDate; // Due date for the task (required)
  DateTime? reminderTime; // Optional reminder time
  bool isCompleted; // Completion status

  /// Constructor for creating a new Task instance
  Task({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    this.reminderTime,
    this.isCompleted = false, // Default to not completed
  });

  /// Converts Task object to JSON format for storage
  /// Handles optional fields and DateTime serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description, // Can be null
      'dueDate': dueDate.toIso8601String(), // Convert DateTime to ISO string
      'reminderTime': reminderTime?.toIso8601String(), // Handle optional reminder
      'isCompleted': isCompleted,
    };
  }

  /// Creates Task object from JSON data
  /// Handles DateTime parsing and optional field deserialization
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'], // Can be null
      dueDate: DateTime.parse(json['dueDate']), // Parse ISO string to DateTime
      reminderTime: json['reminderTime'] != null
          ? DateTime.parse(json['reminderTime']) // Parse optional reminder
          : null,
      isCompleted: json['isCompleted'] ?? false, // Default to false if missing
    );
  }
}