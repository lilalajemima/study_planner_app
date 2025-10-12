import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';

/// Calendar screen providing monthly view of tasks
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now(); // Currently focused calendar day
  DateTime? _selectedDay; // Currently selected day for task display
  final StorageService storage = StorageService();
  List<Task> _selectedTasks = []; // Tasks for selected day
  Map<DateTime, List<Task>> _tasksByDate = {}; // Map of dates to their tasks
  Set<DateTime> _datesWithTasks = {}; // Set of dates that have tasks 

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now(); // Default to current day
    _loadAllTasks(); // Load all tasks for calendar population
  }

  /// Loads all tasks and organizes them by date for calendar display
  Future<void> _loadAllTasks() async {
    final allTasks = await storage.loadTasks();
    final Map<DateTime, List<Task>> taskMap = {};
    final Set<DateTime> dates = {};

    // Organize tasks by date for efficient calendar rendering
    for (var task in allTasks) {
      final date = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      if (taskMap[date] == null) {
        taskMap[date] = [];
      }
      taskMap[date]!.add(task);
      dates.add(date); // Tracks  which dates have tasks
    }

    setState(() {
      _tasksByDate = taskMap;
      _datesWithTasks = dates;
    });

    _loadTasksForSelectedDay(); // Load tasks for initially selected day
  }

  /// Loads tasks specifically for the currently selected day
  Future<void> _loadTasksForSelectedDay() async {
    if (_selectedDay != null) {
      final tasks = await storage.getTasksByDate(_selectedDay!);
      setState(() {
        _selectedTasks = tasks;
      });
    }
  }

  /// Retrieves tasks for a specific calendar day
  List<Task> _getTasksForDay(DateTime day) {
    final dateKey = DateTime(day.year, day.month, day.day);
    return _tasksByDate[dateKey] ?? [];
  }

  /// Custom day builder for calendar cells
  /// Highlights dates with tasks, selected day, and current day
  Widget? _cellBuilder(BuildContext context, DateTime day, DateTime focusedDay) {
    final dateKey = DateTime(day.year, day.month, day.day);
    final hasTasks = _datesWithTasks.contains(dateKey);
    final isSelected = _selectedDay != null && isSameDay(_selectedDay, day);
    final isToday = isSameDay(day, DateTime.now());

    if (!hasTasks && !isSelected && !isToday) {
      return null; 
    }

    return Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF3A6444) // Hunter green for selected day
            : isToday
            ? const Color(0xFF60935D).withOpacity(0.2) // Light green for today
            : hasTasks
            ? const Color(0xFF8DA52F).withOpacity(0.15) // Apple green tint for task days
            : null,
        border: isToday && !isSelected
            ? Border.all(color: const Color(0xFF60935D), width: 2) // Border for today
            : hasTasks && !isSelected
            ? Border.all(color: const Color(0xFF8DA52F), width: 1.5) // Border for task days
            : null,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: isSelected
                ? Colors.white // White text on selected day
                : isToday
                ? const Color(0xFF3A6444) // Dark green for today
                : hasTasks
                ? const Color(0xFF14342B) // Dark text for task days
                : null,
            fontWeight: hasTasks || isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

 // Builds the main UI for the calendar screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
      ),
      body: Column(
        children: [
          // Calendar widget container
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TableCalendar(
              focusedDay: _focusedDay,
              firstDay: DateTime.utc(2020, 1, 1), // Calendar range start
              lastDay: DateTime.utc(2030, 12, 31), // Calendar range end
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                _loadTasksForSelectedDay(); // Load tasks when day is selected
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: const Color(0xFF60935D).withOpacity(0.3), // Asparagus light for today
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF60935D), width: 2),
                ),
                selectedDecoration: const BoxDecoration(
                  color: Color(0xFF3A6444), // Hunter green for selected day
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Color(0xFF8DA52F), // Apple green for task markers
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 1,
                markersAlignment: Alignment.bottomCenter,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14342B),
                ),
                leftChevronIcon: const Icon(
                  Icons.chevron_left,
                  color: Color(0xFF3A6444),
                ),
                rightChevronIcon: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF3A6444),
                ),
              ),
              eventLoader: _getTasksForDay, // Load tasks for calendar event dots
            ),
          ),
          const SizedBox(height: 8),
          // Selected day tasks header
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: const Color(0xFF3A6444).withOpacity(0.05), 
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A6444),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.event_note,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedDay == null
                        ? 'Select a date'
                        : 'Tasks for ${_formatDate(_selectedDay!)}', 
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14342B),
                    ),
                  ),
                ),
                if (_selectedTasks.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF60935D), // Task count badge
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_selectedTasks.length}', // Task count
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Tasks list for selected day
          Expanded(
            child: _selectedTasks.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A6444).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.event_busy,
                      size: 48,
                      color: Color(0xFF3A6444),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tasks for this day',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _selectedTasks.length,
              itemBuilder: (context, index) {
                final task = _selectedTasks[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? const Color(0xFF60935D).withOpacity(0.2) // Green for completed
                            : const Color(0xFF3A6444).withOpacity(0.1), // Grey for pending
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                        color: task.isCompleted
                            ? const Color(0xFF60935D) // Green check
                            : const Color(0xFF3A6444), // Grey circle
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough // Strikethrough for completed
                            : null,
                        color: task.isCompleted
                            ? Colors.grey // Grey text for completed
                            : const Color(0xFF14342B), // Dark text for pending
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
                    trailing: task.isCompleted
                        ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF60935D).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Done', 
                        style: TextStyle(
                          color: Color(0xFF60935D),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Formats date for display in a readable format
  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}