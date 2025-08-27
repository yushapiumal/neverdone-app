import 'dart:ui'; // Required for BackdropFilter
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/task_model.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;
  final String username;
  final Function(Task) onTaskUpdated;

  const EditTaskScreen({
    super.key,
    required this.task,
    required this.username,
    required this.onTaskUpdated,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _taskController;
  late TextEditingController _clientController;
  late TextEditingController _projectController;
  late TextEditingController _assigneeController;
  late TextEditingController _notesController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  String _priority = 'Low';
  String _status = 'to do';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _taskController = TextEditingController(text: widget.task.task);
    _clientController = TextEditingController(text: widget.task.client);
    _projectController = TextEditingController(text: widget.task.project);
    _assigneeController = TextEditingController(text: widget.task.assignee);
    _notesController = TextEditingController(text: widget.task.notes);
    _startDateController = TextEditingController(text: widget.task.startDate);
    _endDateController = TextEditingController(text: widget.task.endDate ?? '');
    _priority = widget.task.priority;
    _status = _normalizeStatus(widget.task.status);
  }

  String _normalizeStatus(String? status) {
    if (status == null) return 'to do';
    switch (status.toLowerCase()) {
      case 'todo':
      case 'to do':
        return 'to do';
      case 'inprogress':
      case 'in progress':
        return 'inprogress';
      case 'onhold':
      case 'on hold':
        return 'onhold';
      case 'done':
        return 'done';
      default:
        return 'to do';
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    _clientController.dispose();
    _projectController.dispose();
    _assigneeController.dispose();
    _notesController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _updateTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final updatedTask = await ApiServices.updateTask(
        widget.task.id,
        {
          'task': _taskController.text,
          'client': _clientController.text,
          'project': _projectController.text,
          'priority': _priority,
          'assignee': _assigneeController.text,
          'status': _status,
          'start_date': _startDateController.text,
          'end_date': _endDateController.text,
          'notes': _notesController.text,
          'tenant': widget.task.tenant,
          'assigner': widget.task.assigner,
          'created': widget.task.created,
          'created_by': widget.task.createdBy,
          'archived': widget.task.archived,
          'archived_by': widget.task.archivedBy,
          'archived_date': widget.task.archivedDate,
          'dependencies': widget.task.dependencies,
          'subtasks': widget.task.subtasks,
          'activity': widget.task.activity,
        },
      );
      if (updatedTask != null) {
        widget.onTaskUpdated(updatedTask);
        print('Updated task ${widget.task.id} with new data: ${_taskController.text}, ${_status}');
        Navigator.pop(context);
      } else {
        throw Exception('Updated task is null');
      }
    } catch (e) {
      print('Error updating task ${widget.task.id}: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update task: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Task',
          style: textTheme.headlineSmall!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onBackground),
      ),
      extendBodyBehindAppBar: true,
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            decoration: BoxDecoration(
              image: themeProvider.backgroundImage,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outlineVariant.withOpacity(0.3),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFormField(
                                  controller: _taskController,
                                  decoration: InputDecoration(
                                    labelText: 'Task Name',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a task name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _clientController,
                                  decoration: InputDecoration(
                                    labelText: 'Client',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _projectController,
                                  decoration: InputDecoration(
                                    labelText: 'Project',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _priority,
                                  decoration: InputDecoration(
                                    labelText: 'Priority',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  dropdownColor: colorScheme.surface,
                                  items: ['Highest', 'High', 'Medium', 'Low']
                                      .map((priority) => DropdownMenuItem(
                                            value: priority,
                                            child: Text(
                                              priority,
                                              style: TextStyle(color: colorScheme.onSurface),
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _priority = value!;
                                    });
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _assigneeController,
                                  decoration: InputDecoration(
                                    labelText: 'Assignee',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _status,
                                  decoration: InputDecoration(
                                    labelText: 'Status',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  dropdownColor: colorScheme.surface,
                                  items: ['to do', 'inprogress', 'onhold', 'done']
                                      .map((status) => DropdownMenuItem(
                                            value: status,
                                            child: Text(
                                              status,
                                              style: TextStyle(color: colorScheme.onSurface),
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _status = value!;
                                    });
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _startDateController,
                                  decoration: InputDecoration(
                                    labelText: 'Start Date (YYYY-MM-DD)',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a start date';
                                    }
                                    try {
                                      DateTime.parse(value);
                                      return null;
                                    } catch (e) {
                                      return 'Invalid date format';
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _endDateController,
                                  decoration: InputDecoration(
                                    labelText: 'End Date (YYYY-MM-DD)',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty) {
                                      try {
                                        DateTime.parse(value);
                                        return null;
                                      } catch (e) {
                                        return 'Invalid date format';
                                      }
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _notesController,
                                  decoration: InputDecoration(
                                    labelText: 'Notes',
                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                  ),
                                  style: TextStyle(color: colorScheme.onSurface),
                                  maxLines: 3,
                                ),
                                const SizedBox(height: 24),
                                _isLoading
                                    ? Center(
                                        child: CircularProgressIndicator(
                                          color: colorScheme.primary,
                                        ),
                                      )
                                    : SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: _updateTask,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: colorScheme.primary,
                                            foregroundColor: colorScheme.onPrimary,
                                            padding: const EdgeInsets.symmetric(vertical: 16),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(
                                            'Save Changes',
                                            style: textTheme.labelLarge,
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}