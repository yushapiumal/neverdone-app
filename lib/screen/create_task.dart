import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:neverdone/screen/task_model.dart';
import 'package:neverdone/provider/theme_provider.dart';
import 'dart:ui';

class AddTaskModal extends StatefulWidget {
  final ValueChanged<Task> onTaskAdded;
  final String username;

  const AddTaskModal({
    super.key,
    required this.onTaskAdded,
    required this.username,
  });

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  final _formKey = GlobalKey<FormState>();
  final _taskNameController = TextEditingController();
  final _notesController = TextEditingController();
  final _startDateController = TextEditingController();
  final _keyController = TextEditingController();
  final _assignerController = TextEditingController();
  final _assigneeController = TextEditingController();
  String _priority = 'Medium';
  String _status = 'todo';
  String _endDate = '';
  String _client = 'Personal';
  String _project = 'General';
  List<String> _users = [];
  Map<String, String> _userIdMap = {};
  List<String> _clients = ['Personal'];
  List<String> _projects = ['General'];
  bool _isLoadingClients = false;
  bool _isLoadingProjects = false;
  bool _isLoadingUsers = false;
  bool _isAnimated = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
    _loadProjects();
    _loadUsers();
    _startDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _endDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _assignerController.text = widget.username;
    _assigneeController.text = widget.username;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isAnimated = true;
        });
      }
    });
  }

  void _resetForm() {
    setState(() {
      _formKey.currentState?.reset();
      _taskNameController.clear();
      _notesController.clear();
      _keyController.clear();
      _startDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _endDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _priority = 'Medium';
      _status = 'todo';
      _client = 'Personal';
      _project = 'General';
      _assigneeController.text = widget.username;
      _assignerController.text = widget.username;
    });
  }

  Future<void> _loadClients() async {
    setState(() => _isLoadingClients = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('authToken');
      if (authToken == null) throw Exception('Not authenticated');

      final response = await http.get(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/settings/get-clients'),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        final clients = jsonDecode(response.body) as List;
        setState(() {
          _clients = ['Personal'] + clients.map((c) => c['name'].toString()).toList();
          _isLoadingClients = false;
        });
      } else {
        throw Exception('Failed to load clients');
      }
    } catch (error) {
      setState(() => _isLoadingClients = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.95),
            content: Text(
              'Failed to load clients: $error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoadingProjects = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('authToken');
      if (authToken == null) throw Exception('Not authenticated');

      final response = await http.get(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/settings/get-projects'),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        final projects = jsonDecode(response.body) as List;
        setState(() {
          _projects = ['General'] + projects.map((p) => p['name'].toString()).toList();
          _isLoadingProjects = false;
        });
      } else {
        throw Exception('Failed to load projects');
      }
    } catch (error) {
      setState(() => _isLoadingProjects = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.95),
            content: Text(
              'Failed to load projects: $error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('authToken');
      if (authToken == null) throw Exception('Not authenticated');

      final response = await http.get(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/users/get-assignees'),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final users = data['users'] as List;
        setState(() {
          _userIdMap = {for (var user in users) user['username'].toString(): user['_id'].toString()};
          _users = [
            widget.username,
            ...users.map((u) => u['username'].toString()).where((name) => name != widget.username),
          ];
          _isLoadingUsers = false;
        });
      } else {
        throw Exception('Failed to load users');
      }
    } catch (error) {
      setState(() => _isLoadingUsers = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.95),
            content: Text(
              'Failed to load users: $error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, String field) async {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colorScheme.primary,
              onPrimary: colorScheme.onPrimary,
              surface: colorScheme.surface,
              onSurface: colorScheme.onSurface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                textStyle: textTheme.labelLarge,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        if (field == 'start') {
          _startDateController.text = formattedDate;
        } else if (field == 'end') {
          _endDate = formattedDate;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(
            'Please select an end date',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onError,
                ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('authToken');
      if (authToken == null) throw Exception('Not authenticated');

      final assigner = _assignerController.text;
      final assignee = _assigneeController.text;

      if (DateTime.parse(_endDate).isBefore(DateTime.parse(_startDateController.text))) {
        throw Exception('End date must be on or after start date');
      }

      final payload = {
        'task': _taskNameController.text,
        'priority': _priority.toLowerCase(),
        'assigner': assigner,
        'assignee': assignee,
        'status': _status,
        'start_date': _startDateController.text,
        'end_date': _endDate,
        'key': _keyController.text.isEmpty ? null : _keyController.text,
        'notes': _notesController.text.isEmpty ? null : _notesController.text,
        'client': _client,
        'project': _project,
      };

      print('Sending payload: $payload');

      final response = await http.post(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/tasks/add-tasks'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      print('Response status: ${response.statusCode}, body: ${response.body}');

      if (response.statusCode == 201) {
        final newTask = Task.fromJson(jsonDecode(response.body));
        widget.onTaskAdded(newTask);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              content: Text(
                'Task added successfully!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
          _resetForm();
        }
      } else {
        throw Exception('Failed to add task: ${response.body}');
      }
    } catch (error) {
      print('Error adding task: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.error,
            content: Text(
              'Failed to add task: $error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onError,
                  ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                image: themeProvider.backgroundImage,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withOpacity(0.3),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withOpacity(0.2),
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withOpacity(0.95),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Add Task',
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16), // Added spacing between header and form
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7, // Fixed height for form
                      child: Form(
                        key: _formKey,
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                            left: 16.0,
                            right: 16.0,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: colorScheme.surface.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: colorScheme.outlineVariant.withOpacity(0.3),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.easeInOut,
                                          transform: _isAnimated
                                              ? Matrix4.translationValues(0, 0, 0)
                                              : Matrix4.translationValues(
                                                  MediaQuery.of(context).size.width, 0, 0),
                                          transformAlignment: Alignment.centerRight,
                                          child: TextFormField(
                                            controller: _taskNameController,
                                            decoration: InputDecoration(
                                              labelText: 'Task Name',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              filled: true,
                                              fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                            ),
                                            style: TextStyle(color: colorScheme.onSurface),
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Please enter a task name';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.easeInOut,
                                          transform: _isAnimated
                                              ? Matrix4.translationValues(0, 0, 0)
                                              : Matrix4.translationValues(
                                                  MediaQuery.of(context).size.width, 0, 0),
                                          transformAlignment: Alignment.centerRight,
                                          child: TextFormField(
                                            controller: _keyController,
                                            decoration: InputDecoration(
                                              labelText: 'Key (optional)',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              filled: true,
                                              fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                            ),
                                            style: TextStyle(color: colorScheme.onSurface),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _isLoadingClients
                                                  ? Center(
                                                      child: CircularProgressIndicator(
                                                        color: colorScheme.primary,
                                                      ),
                                                    )
                                                  : DropdownButtonFormField<String>(
                                                      value: _client,
                                                      decoration: InputDecoration(
                                                        labelText: 'Client',
                                                        border: OutlineInputBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        filled: true,
                                                        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                      ),
                                                      style: TextStyle(color: colorScheme.onSurface),
                                                      dropdownColor: colorScheme.surface,
                                                      items: _clients
                                                          .map((client) => DropdownMenuItem(
                                                                value: client,
                                                                child: Text(
                                                                  client,
                                                                  style: TextStyle(color: colorScheme.onSurface),
                                                                ),
                                                              ))
                                                          .toList(),
                                                      onChanged: (value) => setState(() => _client = value!),
                                                    ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: _isLoadingProjects
                                                  ? Center(
                                                      child: CircularProgressIndicator(
                                                        color: colorScheme.primary,
                                                      ),
                                                    )
                                                  : DropdownButtonFormField<String>(
                                                      value: _project,
                                                      decoration: InputDecoration(
                                                        labelText: 'Project',
                                                        border: OutlineInputBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        filled: true,
                                                        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                      ),
                                                      style: TextStyle(color: colorScheme.onSurface),
                                                      dropdownColor: colorScheme.surface,
                                                      items: _projects
                                                          .map((project) => DropdownMenuItem(
                                                                value: project,
                                                                child: Text(
                                                                  project,
                                                                  style: TextStyle(color: colorScheme.onSurface),
                                                                ),
                                                              ))
                                                          .toList(),
                                                      onChanged: (value) => setState(() => _project = value!),
                                                    ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: DropdownButtonFormField<String>(
                                                value: _priority,
                                                decoration: InputDecoration(
                                                  labelText: 'Priority',
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  filled: true,
                                                  fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                  labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                ),
                                                style: TextStyle(color: colorScheme.onSurface),
                                                dropdownColor: colorScheme.surface,
                                                items: ['High', 'Medium', 'Low']
                                                    .map((priority) => DropdownMenuItem(
                                                          value: priority,
                                                          child: Text(
                                                            priority,
                                                            style: TextStyle(color: colorScheme.onSurface),
                                                          ),
                                                        ))
                                                    .toList(),
                                                onChanged: (value) => setState(() => _priority = value!),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: DropdownButtonFormField<String>(
                                                value: _status,
                                                decoration: InputDecoration(
                                                  labelText: 'Status',
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  filled: true,
                                                  fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                  labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                ),
                                                style: TextStyle(color: colorScheme.onSurface),
                                                dropdownColor: colorScheme.surface,
                                                items: ['todo', 'inprogress', 'onhold', 'done']
                                                    .map((status) => DropdownMenuItem(
                                                          value: status,
                                                          child: Text(
                                                            status,
                                                            style: TextStyle(color: colorScheme.onSurface),
                                                          ),
                                                        ))
                                                    .toList(),
                                                onChanged: (value) => setState(() => _status = value!),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: InkWell(
                                                onTap: () => _selectDate(context, 'start'),
                                                child: InputDecorator(
                                                  decoration: InputDecoration(
                                                    labelText: 'Start Date',
                                                    border: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    enabledBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    focusedBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    filled: true,
                                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                    suffixIcon: Icon(
                                                      Icons.calendar_today,
                                                      color: colorScheme.primary,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _startDateController.text,
                                                    style: TextStyle(color: colorScheme.onSurface),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: InkWell(
                                                onTap: () => _selectDate(context, 'end'),
                                                child: InputDecorator(
                                                  decoration: InputDecoration(
                                                    labelText: 'End Date',
                                                    border: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    enabledBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    focusedBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    filled: true,
                                                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                    suffixIcon: Icon(
                                                      Icons.calendar_today,
                                                      color: colorScheme.primary,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _endDate.isEmpty ? 'Select date' : _endDate,
                                                    style: TextStyle(color: colorScheme.onSurface),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _isLoadingUsers
                                                  ? Center(
                                                      child: CircularProgressIndicator(
                                                        color: colorScheme.primary,
                                                      ),
                                                    )
                                                  : DropdownButtonFormField<String>(
                                                      value: _assignerController.text,
                                                      decoration: InputDecoration(
                                                        labelText: 'Assigner',
                                                        border: OutlineInputBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        filled: true,
                                                        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                      ),
                                                      style: TextStyle(color: colorScheme.onSurface),
                                                      dropdownColor: colorScheme.surface,
                                                      items: _users
                                                          .map((user) => DropdownMenuItem(
                                                                value: user,
                                                                child: Text(
                                                                  user,
                                                                  style: TextStyle(color: colorScheme.onSurface),
                                                                ),
                                                              ))
                                                          .toList(),
                                                      onChanged: (value) =>
                                                          setState(() => _assignerController.text = value!),
                                                      validator: (value) {
                                                        if (value == null || value.isEmpty) {
                                                          return 'Please select an assigner';
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _isLoadingUsers
                                                  ? Center(
                                                      child: CircularProgressIndicator(
                                                        color: colorScheme.primary,
                                                      ),
                                                    )
                                                  : DropdownButtonFormField<String>(
                                                      value: _assigneeController.text,
                                                      decoration: InputDecoration(
                                                        labelText: 'Assignee',
                                                        border: OutlineInputBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        filled: true,
                                                        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                                        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                                      ),
                                                      style: TextStyle(color: colorScheme.onSurface),
                                                      dropdownColor: colorScheme.surface,
                                                      items: _users
                                                          .map((user) => DropdownMenuItem(
                                                                value: user,
                                                                child: Text(
                                                                  user,
                                                                  style: TextStyle(color: colorScheme.onSurface),
                                                                ),
                                                              ))
                                                          .toList(),
                                                      onChanged: (value) =>
                                                          setState(() => _assigneeController.text = value!),
                                                      validator: (value) {
                                                        if (value == null || value.isEmpty) {
                                                          return 'Please select an assignee';
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.easeInOut,
                                          transform: _isAnimated
                                              ? Matrix4.translationValues(0, 0, 0)
                                              : Matrix4.translationValues(
                                                  MediaQuery.of(context).size.width, 0, 0),
                                          transformAlignment: Alignment.centerRight,
                                          child: TextFormField(
                                            controller: _notesController,
                                            decoration: InputDecoration(
                                              labelText: 'Notes (optional)',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.outlineVariant),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: colorScheme.primary, width: 2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              filled: true,
                                              fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                                            ),
                                            style: TextStyle(color: colorScheme.onSurface),
                                            maxLines: 3,
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        Center(
                                          child: _isLoadingClients || _isLoadingProjects || _isLoadingUsers || _isSubmitting
                                              ? CircularProgressIndicator(
                                                  color: colorScheme.primary,
                                                )
                                              : SizedBox(
                                                  width: 200,
                                                  child: ElevatedButton(
                                                    onPressed: _submitForm,
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: colorScheme.primary,
                                                      foregroundColor: colorScheme.onPrimary,
                                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(24),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'Add Task',
                                                      style: textTheme.labelLarge?.copyWith(
                                                        color: colorScheme.onPrimary,
                                                      ),
                                                    ),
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _taskNameController.dispose();
    _notesController.dispose();
    _startDateController.dispose();
    _assignerController.dispose();
    _assigneeController.dispose();
    _keyController.dispose();
    super.dispose();
  }
}