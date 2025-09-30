import 'package:flutter/material.dart'; // Add this import

class Task {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final String assignedTo;
  final String createdBy;
  final DateTime dueDate;
  final TaskStatus status;
  final int priority; // 1: Low, 2: Medium, 3: High, 4: Critical
  final List<SubTask> subTasks;
  final DateTime createdAt;
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.createdBy,
    required this.dueDate,
    required this.status,
    required this.priority,
    this.subTasks = const [],
    required this.createdAt,
    this.completedAt,
  });

  double get progress {
    if (subTasks.isEmpty) return status == TaskStatus.completed ? 1.0 : 0.0;
    final completed = subTasks.where((st) => st.status == TaskStatus.completed).length;
    return completed / subTasks.length;
  }

  bool get isOverdue => dueDate.isBefore(DateTime.now()) && status != TaskStatus.completed;

  String get priorityText {
    switch (priority) {
      case 1: return 'Low';
      case 2: return 'Medium';
      case 3: return 'High';
      case 4: return 'Critical';
      default: return 'Medium';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case 1: return Colors.green;
      case 2: return Colors.blue;
      case 3: return Colors.orange;
      case 4: return Colors.red;
      default: return Colors.blue;
    }
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] ?? '',
      projectId: map['projectId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      assignedTo: map['assignedTo'] ?? '',
      createdBy: map['createdBy'] ?? '',
      dueDate: DateTime.parse(map['dueDate'] ?? DateTime.now().add(const Duration(days: 7)).toIso8601String()),
      status: _parseStatus(map['status']),
      priority: map['priority'] ?? 2,
      subTasks: List<Map<String, dynamic>>.from(map['subTasks'] ?? [])
          .map((st) => SubTask.fromMap(st))
          .toList(),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'createdBy': createdBy,
      'dueDate': dueDate.toIso8601String(),
      'status': status.toString().split('.').last,
      'priority': priority,
      'subTasks': subTasks.map((st) => st.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  static TaskStatus _parseStatus(String status) {
    switch (status) {
      case 'pending':
        return TaskStatus.pending;
      case 'inProgress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'onHold':
        return TaskStatus.onHold;
      case 'cancelled':
        return TaskStatus.cancelled;
      default:
        return TaskStatus.pending;
    }
  }
}

class SubTask {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final DateTime? completedAt;

  SubTask({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.completedAt,
  });

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: Task._parseStatus(map['status']),
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.toString().split('.').last,
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}

enum TaskStatus {
  pending,
  inProgress,
  completed,
  onHold,
  cancelled,
}