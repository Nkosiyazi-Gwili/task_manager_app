import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'projects_screen.dart';
import 'tasks_screen.dart';
import 'team_screen.dart';
import 'create_project_screen.dart';
import 'create_task_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Manager - ${_getRoleTitle(user.role)}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (user.role == UserRole.manager || user.role == UserRole.admin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showCreateMenu(user),
              tooltip: 'Create New',
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout(authService);
              } else if (value == 'profile') {
                _showProfile(user);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildCurrentScreen(user),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: _buildNavItems(user.role),
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButton: _buildFloatingActionButton(user),
    );
  }

  Widget _buildCurrentScreen(User user) {
    switch (_currentIndex) {
      case 0:
        return const ProjectsScreen();
      case 1:
        return const TasksScreen();
      case 2:
        return const TeamScreen();
      case 3:
        return const Center(child: Text('Reports Screen - Coming Soon'));
      default:
        return const ProjectsScreen();
    }
  }

  List<BottomNavigationBarItem> _buildNavItems(UserRole role) {
    final baseItems = [
      const BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Projects'),
      const BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
      const BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Team'),
    ];

    if (role == UserRole.admin) {
      return [
        ...baseItems,
        const BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Reports'),
      ];
    }

    return baseItems;
  }

  Widget? _buildFloatingActionButton(User user) {
    if (_currentIndex == 1 && (user.role == UserRole.manager || user.role == UserRole.admin)) {
      return FloatingActionButton(
        onPressed: () => _createTask(user),
        tooltip: 'Create Task',
        child: const Icon(Icons.add),
      );
    }
    return null;
  }

  String _getRoleTitle(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.manager:
        return 'Project Manager';
      case UserRole.employee:
        return 'Team Member';
      default:
        return 'User';
    }
  }

  void _showCreateMenu(User user) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.add_chart),
            title: const Text('Create Project'),
            onTap: () {
              Navigator.pop(context);
              _createProject(user);
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_task),
            title: const Text('Create Task'),
            onTap: () {
              Navigator.pop(context);
              _createTask(user);
            },
          ),
        ],
      ),
    );
  }

  void _createProject(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateProjectScreen(currentUser: user),
      ),
    );
  }

  void _createTask(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTaskScreen(currentUser: user),
      ),
    );
  }

  void _logout(AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              authService.logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showProfile(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileItem(Icons.person, 'Name', user.name),
            _buildProfileItem(Icons.email, 'Email', user.email),
            _buildProfileItem(Icons.work, 'Role', _getRoleTitle(user.role)),
            _buildProfileItem(Icons.calendar_today, 'Member since', 
                user.createdAt.toLocal().toString().split(' ')[0]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}