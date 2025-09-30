import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/project_model.dart';
import '../services/task_service.dart';

class CreateTaskScreen extends StatefulWidget {
  final User currentUser;

  const CreateTaskScreen({super.key, required this.currentUser});

  @override
  _CreateTaskScreenState createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  int _priority = 2; // Medium
  final TaskStatus _status = TaskStatus.pending;

  @override
  Widget build(BuildContext context) {
    final taskService = Provider.of<TaskService>(context);
    final projects = taskService.getProjectsForUser(widget.currentUser.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTaskInfoSection(),
              const SizedBox(height: 20),
              _buildDetailsSection(),
              const SizedBox(height: 20),
              _buildProjectSection(projects),
              const SizedBox(height: 30),
              _buildCreateButton(taskService, projects),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter task title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter task description';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(_dueDate.toLocal().toString().split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDueDate(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _priority,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Low')),
                DropdownMenuItem(value: 2, child: Text('Medium')),
                DropdownMenuItem(value: 3, child: Text('High')),
                DropdownMenuItem(value: 4, child: Text('Critical')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _priority = value;
                  });
                }
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Priority',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectSection(List<Project> projects) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Project Assignment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            projects.isEmpty
                ? const Text('No projects available. Create a project first.')
                : DropdownButtonFormField<String>(
                    items: projects.map((project) {
                      return DropdownMenuItem<String>(
                        value: project.id,
                        child: Text(project.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      // Handle project selection
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Select Project',
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateButton(TaskService taskService, List<Project> projects) {
    return ElevatedButton(
      onPressed: () {
        if (_formKey.currentState!.validate() && projects.isNotEmpty) {
          _createTask(taskService, projects.first.id);
        }
      },
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Create Task',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _createTask(TaskService taskService, String projectId) {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: projectId,
      title: _titleController.text,
      description: _descriptionController.text,
      assignedTo: widget.currentUser.id, // Assign to self for demo
      createdBy: widget.currentUser.id,
      dueDate: _dueDate,
      status: _status,
      priority: _priority,
      subTasks: [],
      createdAt: DateTime.now(),
    );

    taskService.addTask(task);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task created successfully!')),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}