import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  UserRole _selectedRole = UserRole.employee;

  @override
  void initState() {
    super.initState();
    // Pre-fill for demo
    _emailController.text = 'employee@company.com';
    _passwordController.text = 'password123';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildHeader(),
                const SizedBox(height: 40),
                _buildForm(),
                const SizedBox(height: 20),
                _buildDemoCredentials(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Icon(Icons.task_alt, size: 80, color: Colors.blue),
        const SizedBox(height: 16),
        const Text(
          'Task Manager',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Manage your projects and tasks efficiently',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                _isSignUp ? 'Create Account' : 'Sign In',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              
              if (_isSignUp) ..._buildSignUpFields(),
              
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              _buildLoginButton(),
              const SizedBox(height: 16),
              
              _buildToggleAuth(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSignUpFields() {
    return [
      TextFormField(
        controller: _nameController,
        decoration: const InputDecoration(
          labelText: 'Full Name',
          prefixIcon: Icon(Icons.person),
          border: OutlineInputBorder(),
        ),
        validator: _isSignUp
            ? (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              }
            : null,
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<UserRole>(
        value: _selectedRole,
        decoration: const InputDecoration(
          labelText: 'Role',
          prefixIcon: Icon(Icons.work),
          border: OutlineInputBorder(),
        ),
        items: UserRole.values.map((role) {
          return DropdownMenuItem<UserRole>(
            value: role,
            child: Text(
              role.toString().split('.').last.toUpperCase(),
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _selectedRole = value;
            });
          }
        },
      ),
      const SizedBox(height: 16),
    ];
  }

  Widget _buildLoginButton() {
    final authService = Provider.of<AuthService>(context);

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: authService.isLoading ? null : _handleAuth,
        child: authService.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                _isSignUp ? 'SIGN UP' : 'SIGN IN',
                style: const TextStyle(fontSize: 16),
              ),
      ),
    );
  }

  Widget _buildToggleAuth() {
    return TextButton(
      onPressed: () {
        setState(() {
          _isSignUp = !_isSignUp;
        });
      },
      child: Text(
        _isSignUp
            ? 'Already have an account? Sign In'
            : 'Don\'t have an account? Sign Up',
      ),
    );
  }

  Widget _buildDemoCredentials() {
    return Card(
      color: Colors.blue[50],
      child: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Demo Credentials:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Admin: admin@company.com / password123'),
            Text('Manager: manager@company.com / password123'),
            Text('Employee: employee@company.com / password123'),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    bool success;

    if (_isSignUp) {
      success = await authService.register(
        _emailController.text,
        _passwordController.text,
        _nameController.text,
        _selectedRole,
      );
    } else {
      success = await authService.login(
        _emailController.text,
        _passwordController.text,
      );
    }

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentication failed. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}