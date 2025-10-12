# Study Planner App

A Flutter application designed to help students and professionals manage their study schedules and tasks efficiently. The app provides a clean, intuitive interface for task management with calendar integration and local data persistence.

##  App Overview

The Study Planner App  allows users to:
- Create and manage tasks with due dates and optional reminders
- View tasks in daily and monthly calendar formats
- Organize study schedules and track completion progress
- Maintain data locally with persistent storage

## Project Structure

### Directory structure

- lib/
- ├── main.dart                 (Application entry point and main
navigation)
- ├── models/
- │   └── task_model.dart      (Data models for task)
- ├── services/
- │   ├── storage_service.dart (Data persistence layer)
- │   └── reminder_service.dart (Reminder functionality - currently non-working)
- ├── screens/
- │   ├── today_screen.dart    (Daily task view for tasks)
- │   ├── calendar_screen.dart (Monthly calendar view for tasks)
- │   └── setting_screen.dart  (Application settings)
- └── widgets/
-    └── task_dialog.dart     (For creating tasks)

### Architectural Components

- Data layer: The Task Model defines how task data is structured and can easily convert to and from JSON. The Storage Service saves this data locally using SharedPreferences, so tasks stay available even after closing the app.

- Presentation layer: The Main Navigation handles screen transitions using bottom navigation. The app includes three main screens Today, Calendar, and Settings  each with its own features. It also uses Reusable Widgets, like modular dialogs, for creating tasks

- Business logic layer: Task Management handles creating, reading, updating, and deleting tasks, as well as filtering them by date. State Management uses Flutter’s built-in setState to keep the UI updated in real time.

## Features that have been implemented: 

Task Management System
- Create tasks with required titles and due dates
- Optional descriptions and reminder times
- Mark tasks as complete/incomplete
- Delete tasks with confirmation dialogs

Calendar Integration
- Monthly calendar view using table_calendar package
- Visual indicators for dates with scheduled tasks
- Task list display for selected dates

Data Persistence
- Local storage using SharedPreferences
- JSON serialization for task data
- Data retention across app sessions

User Interface
- Material Design compliant
- Consistent green-based theme
- Loading states and empty state handling

## Features that dont work:

Reminder system. You can set reminders when creating a task but they are no pop ups/dialog that seem to show 

## How to set up: 
you will need the prerequisites:
- Flutter SDK version 3.0 or higher
- Dart SDK version 2.17 or higher
- Android Studio or VS Code with Flutter

After you can build the app locally: 
- Extract the project files to a local directory
- Open the project in your Flutter dev environment
- Install project dependencies using flutter pub get 
- Run the app on an emulator or a physical device using flutter run

## Resources I used: 

https://youtube.com/playlist?list=PL82uaKJraAILRBFE1XhCyfvu-Fclc6vv1&si=W35FrhW0YCsrwKzY 

The official flutter documentation https://docs.flutter.dev/ui/widgets 