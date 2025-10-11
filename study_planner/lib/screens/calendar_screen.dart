import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final StorageService storage = StorageService();
  List<Task> _selectedTasks = [];
  Map<DateTime, List<Task>> _tasksByDate = {};
  Set<DateTime> _datesWithTasks = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadAllTasks();
  }

  Future<void> _loadAllTasks() async {
    final allTasks = await storage.loadTasks();
    final Map<DateTime, List<Task>> taskMap = {};
    final Set<DateTime> dates = {};

    for (var task in allTasks) {
      final date = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      if (taskMap[date] == null) {
        taskMap[date] = [];
      }
      taskMap[date]!.add(task);
      dates.add(date);
    }

    setState(() {
      _tasksByDate = taskMap;
      _datesWithTasks = dates;
    });

    _loadTasksForSelectedDay();
  }

  Future<void> _loadTasksForSelectedDay() async {
    if (_selectedDay != null) {
      final tasks = await storage.getTasksByDate(_selectedDay!);
      setState(() {
        _selectedTasks = tasks;
      });
    }
  }

  List<Task> _getTasksForDay(DateTime day) {
    final dateKey = DateTime(day.year, day.month, day.day);
    return _tasksByDate[dateKey] ?? [];
  }

  // Custom day builder to highlight dates with tasks
  Widget? _cellBuilder(BuildContext context, DateTime day, DateTime focusedDay) {
    final dateKey = DateTime(day.year, day.month, day.day);
    final hasTasks = _datesWithTasks.contains(dateKey);
    final isSelected = _selectedDay != null && isSameDay(_selectedDay, day);
    final isToday = isSameDay(day, DateTime.now());

    if (!hasTasks && !isSelected && !isToday) {
      return null; // Use default styling
    }

    return Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF3A6444)
            : isToday
            ? const Color(0xFF60935D).withOpacity(0.2)
            : hasTasks
            ? const Color(0xFF8DA52F).withOpacity(0.15)
            : null,
        border: isToday && !isSelected
            ? Border.all(color: const Color(0xFF60935D), width: 2)
            : hasTasks && !isSelected
            ? Border.all(color: const Color(0xFF8DA52F), width: 1.5)
            : null,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : isToday
                ? const Color(0xFF3A6444)
                : hasTasks
                ? const Color(0xFF14342B)
                : null,
            fontWeight: hasTasks || isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
      ),
      body: Column(
        children: [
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
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                _loadTasksForSelectedDay();
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: const Color(0xFF60935D).withOpacity(0.3), // Asparagus light
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF60935D), width: 2),
                ),
                selectedDecoration: const BoxDecoration(
                  color: Color(0xFF3A6444), // Hunter green
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Color(0xFF8DA52F), // Apple green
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
              eventLoader: _getTasksForDay,
            ),
          ),
          const SizedBox(height: 8),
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
                      color: const Color(0xFF60935D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_selectedTasks.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
                            ? const Color(0xFF60935D).withOpacity(0.2)
                            : const Color(0xFF3A6444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                        color: task.isCompleted
                            ? const Color(0xFF60935D)
                            : const Color(0xFF3A6444),
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? Colors.grey
                            : const Color(0xFF14342B),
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

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}