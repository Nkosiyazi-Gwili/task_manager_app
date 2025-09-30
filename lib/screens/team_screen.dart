import 'package:flutter/material.dart';
import '../models/user_model.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // For demo purposes, we'll show mock team members
    final mockTeam = [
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
      User(
        id: '4',
        email: 'developer@company.com',
        name: 'Senior Developer',
        role: UserRole.employee,
        createdAt: DateTime.now(),
      ),
      User(
        id: '5',
        email: 'designer@company.com',
        name: 'UI/UX Designer',
        role: UserRole.employee,
        createdAt: DateTime.now(),
      ),
    ];

    return Scaffold(
      body: ListView.builder(
        itemCount: mockTeam.length,
        itemBuilder: (context, index) {
          final member = mockTeam[index];
          return TeamMemberCard(member: member);
        },
      ),
    );
  }
}

class TeamMemberCard extends StatelessWidget {
  final User member;

  const TeamMemberCard({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(member.role),
          child: Text(
            member.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(member.name),
        subtitle: Text(member.email),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getRoleColor(member.role).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _getRoleText(member.role),
            style: TextStyle(
              color: _getRoleColor(member.role),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.manager:
        return Colors.blue;
      case UserRole.employee:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getRoleText(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.manager:
        return 'MANAGER';
      case UserRole.employee:
        return 'TEAM MEMBER';
      default:
        return 'UNKNOWN';
    }
  }
}