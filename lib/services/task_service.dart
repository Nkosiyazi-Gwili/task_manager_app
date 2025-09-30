import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../models/project_model.dart';

class TaskService with ChangeNotifier {
  final List<Task> _tasks = [];
  final List<Project> _projects = [];

  List<Task> get tasks => _tasks;
  List<Project> get projects => _projects;

  TaskService() {
    _initializeMockData();
  }

  void _initializeMockData() {
    // Mock projects
    _projects.addAll([
      Project(
        id: '1',
        name: 'Mobile App Development',
        description: 'Develop a new Flutter mobile application',
        managerId: '2',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 30)),
        status: ProjectStatus.active,
        teamMembers: ['2', '3'],
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      Project(
        id: '2',
        name: 'Website Redesign',
        description: 'Redesign company website with modern UI',
        managerId: '2',
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        endDate: DateTime.now().add(const Duration(days: 45)),
        status: ProjectStatus.active,
        teamMembers: ['2', '3'],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ]);

    // Mock tasks
    _tasks.addAll([
      Task(
        id: '1',
        projectId: '1',
        title: 'Design Home Screen',
        description: 'Create UI design for the main home screen',
        assignedTo: '3',
        createdBy: '2',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        status: TaskStatus.inProgress,
        priority: 3,
        subTasks: [
          SubTask(
            id: '1-1',
            title: 'Create wireframe',
            description: 'Design basic wireframe layout',
            status: TaskStatus.completed,
          ),
          SubTask(
            id: '1-2',
            title: 'Design UI components',
            description: 'Create reusable UI components',
            status: TaskStatus.inProgress,
          ),
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Task(
        id: '2',
        projectId: '1',
        title: 'Implement Authentication',
        description: 'Set up user authentication system',
        assignedTo: '3',
        createdBy: '2',
        dueDate: DateTime.now().add(const Duration(days: 10)),
        status: TaskStatus.pending,
        priority: 2,
        subTasks: [],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);
  }

  List<Task> getTasksForUser(String userId) {
    return _tasks.where((task) => task.assignedTo == userId).toList();
  }

  List<Task> getTasksForProject(String projectId) {
    return _tasks.where((task) => task.projectId == projectId).toList();
  }

  List<Project> getProjectsForUser(String userId) {
    return _projects.where((project) => project.teamMembers.contains(userId)).toList();
  }

  void addTask(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void updateTaskStatus(String taskId, TaskStatus newStatus) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  void addSubTask(String taskId, SubTask subTask) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index].subTasks.add(subTask);
      notifyListeners();
    }
  }

  void updateSubTaskStatus(String taskId, String subTaskId, TaskStatus newStatus) {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      final subTaskIndex = _tasks[taskIndex].subTasks.indexWhere((st) => st.id == subTaskId);
      if (subTaskIndex != -1) {
        _tasks[taskIndex].subTasks[subTaskIndex] = _tasks[taskIndex].subTasks[subTaskIndex].copyWith(status: newStatus);
        notifyListeners();
      }
    }
  }

  void addProject(Project project) {
    _projects.add(project);
    notifyListeners();
  }
}

// Extension methods for copying objects
extension TaskCopyWith on Task {
  Task copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    String? assignedTo,
    String? createdBy,
    DateTime? dueDate,
    TaskStatus? status,
    int? priority,
    List<SubTask>? subTasks,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      createdBy: createdBy ?? this.createdBy,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      subTasks: subTasks ?? this.subTasks,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

extension SubTaskCopyWith on SubTask {
  SubTask copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    DateTime? completedAt,
  }) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}