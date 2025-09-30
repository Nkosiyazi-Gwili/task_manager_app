import 'package:flutter/foundation.dart';
import '../models/user_model.dart'; // Add this import

class AuthService with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Mock authentication - replace with Firebase Auth later
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2)); // Simulate API call

    // Mock users for demo
    final mockUsers = [
      User(
        id: '1',
        email: 'admin@company.com',
        name: 'Admin User',
        role: UserRole.admin,
        createdAt: DateTime.now(),
      ),
      User(
        id: '2',
        email: 'manager@company.com',
        name: 'Project Manager',
        role: UserRole.manager,
        createdAt: DateTime.now(),
      ),
      User(
        id: '3',
        email: 'employee@company.com',
        name: 'Team Member',
        role: UserRole.employee,
        createdAt: DateTime.now(),
      ),
    ];

    final user = mockUsers.firstWhere(
      (u) => u.email == email && password == 'password123',
      orElse: () => User(id: '', email: '', name: '', role: UserRole.employee, createdAt: DateTime.now()),
    );

    _isLoading = false;

    if (user.id.isNotEmpty) {
      _currentUser = user;
      notifyListeners();
      return true;
    } else {
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> register(String email, String password, String name, UserRole role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _currentUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      role: role,
      createdAt: DateTime.now(),
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }
}