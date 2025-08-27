import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:neverdone/screen/task_model.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class ApiServices {
  static const String baseUrl = "https://dtbl.go.digitable.io:3004/neverdone/api";

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return {
      "statusCode": response.statusCode,
      "body": jsonDecode(response.body),
    };
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      return {
        'statusCode': response.statusCode,
        'body': jsonDecode(response.body),
      };
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }


static Future<List<Assignee>> getAssignees(String token) async {
    final url = Uri.parse('$baseUrl/users/get-assignees');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception("HTTP error ${response.statusCode}");
    }

    final data = jsonDecode(response.body);

    if (data == null || data['users'] == null || data['users'] is! List) {
      throw Exception("Invalid users data");
    }

    List<Assignee> assignees = (data['users'] as List)
        .map((e) => Assignee.fromJson(e))
        .toList();

    return assignees;
  }


  static Future<List<Task>> getTask() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token == null) {
        throw Exception("No token found. Please log in again.");
      }
      print(token);

      final response = await http.get(
        Uri.parse('$baseUrl/tasks?archived=false&unassigned=false'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['tasks'] == null) return [];
        print(data['tasks']);
        final List<dynamic> tasksJson = data['tasks'];
        return tasksJson.map((task) => Task.fromJson(task)).toList();
      } else {
        throw Exception("Failed to fetch tasks. Status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching tasks: $e");
    }
  }

  Future<Task> getTaskById(String taskId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      print('getTaskById: Using token: $token for task $taskId');

      final response = await http.get(
        Uri.parse('$baseUrl/tasks/get-task/$taskId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print('API Response (getTaskById): $jsonData');
        return Task.fromJson(jsonData['task'] ?? jsonData);
      } else {
        print('getTaskById failed: Status code ${response.statusCode}, Body: ${response.body}');
        if (response.statusCode == 403) {
          throw Exception('Authentication error: Invalid or expired token');
        }
        throw Exception('Failed to load task $taskId: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching task $taskId: $e');
      throw Exception('Error fetching task $taskId: $e');
    }
  }

  Future<Map<String, dynamic>> addComment(String taskId, String author, String commentText) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      print('addComment: Using token: $token for task $taskId');

      final response = await http.post(
        Uri.parse('$baseUrl/tasks/add-comment'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'taskId': taskId,
          'comment': commentText,
          'author': author,
        }),
      );

      print('Add comment request: taskId: $taskId, comment: $commentText, author: $author');
      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        print('Add comment response: $jsonData');
        // Update local tasks after adding a comment
        await _updateLocalTasks();
        return jsonData;
      } else {
        print('addComment failed: Status code ${response.statusCode}, Body: ${response.body}');
        throw Exception('Failed to add comment: ${response.statusCode}');
      }
    } catch (e) {
      print('Error adding comment: $e');
      throw Exception('Error adding comment: $e');
    }
  }

  static Future<Task?> updateTask(String taskId, Map<String, dynamic> taskData) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks/update-task/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'id': taskId,
          'details': taskData,
        }),
      );

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        Fluttertoast.showToast(
          msg: "Task updated successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        // Update local tasks after updating
        await _updateLocalTasks();
        return Task.fromJson(jsonData['task'] ?? jsonData);
      } else {
        Fluttertoast.showToast(
          msg: "Failed to update task: ${jsonData['message'] ?? response.body}",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      return null;
    }
  }

  // Helper method to update local tasks
  static Future<void> _updateLocalTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    if (token == null) return;

    final response = await http.get(
      Uri.parse('$baseUrl/tasks?archived=false&unassigned=false'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['tasks'] != null) {
        await prefs.setString('localTasks', jsonEncode(data['tasks']));
      }
    }
  }

  // Method to check for updates in the background
  static Future<void> checkForUpdates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('$baseUrl/tasks?archived=false&unassigned=false'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final serverTasks = data['tasks'] as List<dynamic>? ?? [];
        final localTasksJson = prefs.getString('localTasks') ?? '[]';
        final localTasks = jsonDecode(localTasksJson) as List<dynamic>;

        // Check for new tasks
        if (serverTasks.length > localTasks.length) {
          await AwesomeNotifications().createNotification(
            content: NotificationContent(
              id: 1,
              channelKey: 'task_updates',
              title: 'New Task!',
              body: 'A new task has been added.',
            ),
          );
        }

        // Check for updated tasks or comments
        for (var serverTask in serverTasks) {
          final localTask = localTasks.firstWhere(
            (lt) => lt['id'] == serverTask['id'],
            orElse: () => null,
          );
          if (localTask != null) {
            final serverUpdatedAt = serverTask['updated_at'] ?? '';
            final localUpdatedAt = localTask['updated_at'] ?? '';
            if (serverUpdatedAt != localUpdatedAt) {
              await AwesomeNotifications().createNotification(
                content: NotificationContent(
                  id: 2,
                  channelKey: 'task_updates',
                  title: 'Task Updated!',
                  body: 'Task ${serverTask['task']} has been updated.',
                ),
              );
            }
            // Check for new comments (assuming comments are in task data)
            final serverComments = serverTask['comments']?.length ?? 0;
            final localComments = localTask['comments']?.length ?? 0;
            if (serverComments > localComments) {
              await AwesomeNotifications().createNotification(
                content: NotificationContent(
                  id: 3,
                  channelKey: 'task_updates',
                  title: 'New Comment!',
                  body: 'A new comment has been added to ${serverTask['task']}.',
                ),
              );
            }
          }
        }

        // Update local storage
        await prefs.setString('localTasks', jsonEncode(serverTasks));
      }
    } catch (e) {
      print('Error checking updates: $e');
    }
  }
}