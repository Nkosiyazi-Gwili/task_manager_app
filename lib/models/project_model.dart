class Project {
  final String id;
  final String name;
  final String description;
  final String managerId;
  final DateTime startDate;
  final DateTime endDate;
  final ProjectStatus status;
  final List<String> teamMembers;
  final DateTime createdAt;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.managerId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.teamMembers,
    required this.createdAt,
  });

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      managerId: map['managerId'] ?? '',
      startDate: DateTime.parse(map['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(map['endDate'] ?? DateTime.now().add(const Duration(days: 30)).toIso8601String()),
      status: _parseStatus(map['status']),
      teamMembers: List<String>.from(map['teamMembers'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'managerId': managerId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status.toString().split('.').last,
      'teamMembers': teamMembers,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static ProjectStatus _parseStatus(String status) {
    switch (status) {
      case 'active':
        return ProjectStatus.active;
      case 'completed':
        return ProjectStatus.completed;
      case 'onHold':
        return ProjectStatus.onHold;
      case 'cancelled':
        return ProjectStatus.cancelled;
      default:
        return ProjectStatus.active;
    }
  }

  bool get isOverdue => endDate.isBefore(DateTime.now()) && status != ProjectStatus.completed;
}

enum ProjectStatus {
  active,
  completed,
  onHold,
  cancelled,
}