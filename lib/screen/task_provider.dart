// neverdone/provider/task_provider.dart
import 'package:flutter/material.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/screen/task_model.dart'; // Your Task model


class TaskProvider with ChangeNotifier {
  List<Task> _tasks = []; // Private list to store tasks

  // Getter to access the task list
  List<Task> get tasks => _tasks;

  // Fetch tasks from the API
  Future<void> fetchTasks() async {
    try {
      _tasks = await ApiServices.getTask(); // Fetch tasks from your API
      notifyListeners(); // Notify listeners (e.g., widgets) about the change
    } catch (e) {
      print('Error fetching tasks: $e');
    }
  }

  // Optional: Add a method to add a new task
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    notifyListeners(); // Update UI after adding
    // Optionally sync with API if needed
  }

  // Optional: Update an existing task
  Future<void> updateTask(String taskId, Map<String, dynamic> taskData) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = await ApiServices.updateTask(taskId, taskData) ?? _tasks[index];
      notifyListeners();
    }
  }

  // Optional: Add a comment to a task
  Future<void> addComment(String taskId, String author, String commentText) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      await ApiServices().addComment(taskId, author, commentText);
      await fetchTasks(); // Re-fetch to update comments
    }
  }
}