import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/task_model.dart';
import 'package:neverdone/screen/edit_task.dart'; // Assuming EditTaskScreen exists

class TaskStatusScreen extends StatefulWidget {
  final String status;
  final String username;
  final List<Task> tasks;

  const TaskStatusScreen({
    super.key,
    required this.status,
    required this.username,
    required this.tasks,
  });

  @override
  State<TaskStatusScreen> createState() => _TaskStatusScreenState();
}

class _TaskStatusScreenState extends State<TaskStatusScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('${widget.status} Tasks', style: textTheme.headlineMedium?.copyWith(
          color: colorScheme.onPrimary,
        )),
        backgroundColor: colorScheme.primary,
        elevation: 0,
      ),
      body: Stack(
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: widget.tasks.isEmpty
                ? Center(
                    child: Text(
                      'No tasks in ${widget.status}',
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.tasks.length,
                    itemBuilder: (context, index) {
                      final task = widget.tasks[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        color: colorScheme.surface.withOpacity(0.95),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colorScheme.secondary,
                            child: Text(
                              task.id,
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSecondary,
                              ),
                            ),
                          ),
                          title: Text(
                            task.task,
                            style: textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            task.project,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios,
                            color: colorScheme.onSurface,
                            size: 16,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditTaskScreen(
                                  task: task,
                                  username: widget.username,
                                  onTaskUpdated: (Task updatedTask) {
                                    setState(() {
                                      widget.tasks[index] = updatedTask;
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}