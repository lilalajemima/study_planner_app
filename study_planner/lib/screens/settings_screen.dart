import 'package:flutter/material.dart';
import '../services/storage_service.dart';

// Settings screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService();
  bool _remindersEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Load settings
  Future<void> _loadSettings() async {
    final enabled = await _storageService.loadReminderEnabled();
    setState(() {
      _remindersEnabled = enabled;
      _isLoading = false;
    });
  }

  // Turn reminders on/off
  Future<void> _toggleReminders(bool value) async {
    await _storageService.saveReminderEnabled(value);
    setState(() {
      _remindersEnabled = value;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(value ? 'Reminders enabled' : 'Reminders disabled'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Clear all data
  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will delete all your tasks. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _storageService.clearAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const SizedBox(height: 16),
                
                // Notifications section
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.all(16),
                  child: SwitchListTile(
                    title: const Text('Enable Reminders'),
                    subtitle: const Text('Get notified about tasks'),
                    value: _remindersEnabled,
                    onChanged: _toggleReminders,
                    secondary: const Icon(Icons.notifications_active),
                  ),
                ),
                
                // Storage info
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Storage',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const Card(
                  margin: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.storage),
                        title: Text('Storage Method'),
                        subtitle: Text('SharedPreferences'),
                        trailing: Chip(label: Text('Local')),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Storage Type'),
                        subtitle: Text('JSON format on device'),
                      ),
                    ],
                  ),
                ),
                
                // Data management
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Data',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.all(16),
                  child: ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text(
                      'Clear All Data',
                      style: TextStyle(color: Colors.red),
                    ),
                    subtitle: const Text('Delete all tasks'),
                    onTap: _clearAllData,
                  ),
                ),
              ],
            ),
    );
  }
}