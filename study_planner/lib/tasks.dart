import 'package:flutter/material.dart';
import 'screens/today_screen.dart'; 
import 'screens/calendar_screen.dart'; 
import 'screens/setting_screen.dart';
import '../services/storage_service.dart'; 

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const TodayScreen(),    
    const CalendarScreen(),
    const SettingsScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _getAppBarTitle(),
        backgroundColor: const Color.fromARGB(255, 18, 140, 240),
        foregroundColor: const Color.fromARGB(255, 13, 179, 201),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.today), 
            label: 'Today'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month), 
            label: 'Calendar'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings), 
            label: 'Settings'
          ),
        ],
      ),
    );
  }

  // Dynamic app bar titles
  Widget _getAppBarTitle() {
    switch (_currentIndex) {
      case 0: return const Text("Today's Tasks");
      case 1: return const Text('Calendar');
      case 2: return const Text('Settings');
      default: return const Text('Study Planner');
    }
  }
}