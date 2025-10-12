import 'package:flutter/material.dart';
import 'screens/today_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/setting_screen.dart';
import 'services/reminder_service.dart';

/// Main entry point for the app
/// Initializes the app and sets up the main navigation structure
void main() {
  runApp(const MyApp());
}

/// Root widget of the app 
/// Configures the overall theme and material app structure
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Planner App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: const Color(0xFF3A6444), // Hunter green is the main brand color 
        scaffoldBackgroundColor: const Color(0xFFF5F9F6), // Light green background for easy viewing 
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3A6444),
          primary: const Color(0xFF3A6444), 
          secondary: const Color(0xFF60935D), // Asparagus for secondary elements 
          tertiary: const Color(0xFF8DA52F), // Apple green for accents
          surface: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF3A6444), 
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF60935D), 
          foregroundColor: Colors.white,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF3A6444), 
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

/// Main navigation container that manages bottom navigation between the 3 screens
/// Handles screen switching and initial reminder checks when you start the app
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final ReminderService _reminderService = ReminderService();

  // List of the 3 main screens

  final List<Widget> _screens = [
    const TodayScreen(),
    const CalendarScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Check for reminders when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkReminders();
    });
  }

  Future<void> _checkReminders() async {
    final tasks = await _reminderService.checkReminders();
    if (tasks.isNotEmpty && mounted) {
      await _reminderService.showReminderDialog(context, tasks);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex], // Display the current screen based on the selected index
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index), // Update index by tapping the bar
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.today),
            label: 'Today',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}