// Presentation layer: starts the app, owns shared attendance state, and routes users to role-based screens.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'data/attendance_store.dart';
import 'models/user_role.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reports/reports_screen.dart';
import 'screens/students/student_directory_screen.dart';
import 'screens/teacher/teacher_attendance_screen.dart';

/// Starts the Flutter application and creates the shared attendance store.
void main() {
  runApp(const AttendanceApp());
}

/// Root application widget that owns the single source of attendance data.
class AttendanceApp extends StatefulWidget {
  /// Creates the root widget.
  const AttendanceApp({super.key});

  @override
  State<AttendanceApp> createState() => _AttendanceAppState();
}

/// Keeps the store and signed-in role alive across screen changes.
class _AttendanceAppState extends State<AttendanceApp> {
  /// Shared in-memory data keeps teacher updates visible to admin and reports.
  final AttendanceStore _store = AttendanceStore();

  /// The selected demo role, or null while the login form is shown.
  UserRole? _activeRole;

  /// The currently selected item in the bottom navigation bar.
  int _selectedTab = 0;

  /// Releases the notifier owned by the shared data store.
  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  /// Builds the Material 3 theme and the role-aware application shell.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F7),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: Colors.white,
        ),
      ),
      home: _activeRole == null
          ? LoginScreen(onLogin: _signIn)
          : _buildRoleHome(_activeRole!),
    );
  }

  /// Stores the chosen role and resets navigation after a successful demo login.
  void _signIn(UserRole role) {
    setState(() {
      _activeRole = role;
      _selectedTab = 0;
    });
  }

  /// Builds the role-specific pages while reusing common reports and directory.
  Widget _buildRoleHome(UserRole role) {
    final pages = role == UserRole.teacher
        ? <Widget>[
            TeacherAttendanceScreen(store: _store),
            ReportsScreen(store: _store),
            StudentDirectoryScreen(store: _store),
          ]
        : <Widget>[
            AdminDashboardScreen(store: _store),
            ReportsScreen(store: _store),
            StudentDirectoryScreen(store: _store),
          ];

    final destinations = role == UserRole.teacher
        ? const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Attendance',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Students',
            ),
          ]
        : const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Students',
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          role == UserRole.teacher ? 'Teacher workspace' : 'School overview',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: Chip(
                avatar: Icon(
                  role == UserRole.teacher
                      ? Icons.school
                      : Icons.admin_panel_settings,
                  size: 17,
                ),
                label: Text(role.label),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Switch role',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        destinations: destinations,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
      ),
    );
  }

  /// Returns to role selection so the app can be demonstrated as either role.
  void _signOut() {
    setState(() {
      _activeRole = null;
      _selectedTab = 0;
    });
  }
}
