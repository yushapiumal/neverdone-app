import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/task_model.dart';
import 'dart:convert';

class CalendarScreen extends StatefulWidget {
  final String username;

  const CalendarScreen({super.key, required this.username});

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Task> _tasks = [];
  bool _isLoading = true;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _fetchTasks();
  }

  Future<void> _initializeNotifications() async {
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await _notificationsPlugin.initialize(initializationSettings);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    const androidChannel = AndroidNotificationChannel(
      'task_reminder_channel',
      'Task Reminders',
      description: 'Notifications for task reminders',
      importance: Importance.high,
    );
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> _scheduleReminder(Task task) async {
    if (task.endDate == null || task.endDate!.isEmpty) return;

    try {
      final endDate = DateTime.parse(task.endDate!);
      final reminderDate = endDate.subtract(const Duration(days: 2));

      if (reminderDate.isBefore(DateTime.now())) return;

      const androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Task Reminders',
        channelDescription: 'Notifications for task reminders',
        importance: Importance.high,
        priority: Priority.high,
      );
      const iosDetails = DarwinNotificationDetails();
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        task.id.hashCode,
        'Task Reminder: ${task.task ?? "Untitled Task"}',
        'Task "${task.task ?? "Untitled Task"}" is due on ${DateFormat('MMM dd, yyyy').format(endDate)}',
        tz.TZDateTime.from(reminderDate, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
      print('Scheduled reminder for task "${task.task ?? "Untitled Task"}" on $reminderDate');
    } catch (e) {
      print('Error scheduling reminder for task "${task.task ?? "Unknown"}": $e');
    }
  }

  Future<void> _fetchTasks() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token == null) throw Exception('No token found. Please log in again.');

      final response = await http.get(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/tasks?archived=false&unassigned=false'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['tasks'] == null) {
          setState(() {
            _tasks = [];
            _isLoading = false;
          });
          return;
        }

        final List<dynamic> tasksJson = data['tasks'];
        final tasks = tasksJson.map((task) => Task.fromJson(task)).toList();
        final filteredTasks =
            tasks.where((task) => task.assignee == widget.username).toList();

        setState(() {
          _tasks = filteredTasks;
          _isLoading = false;
        });

        for (var task in filteredTasks) {
          await _scheduleReminder(task);
        }
      } else {
        throw Exception('Failed to fetch tasks. Status code: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.95),
            content: Text(
              'Error fetching tasks: $e',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        );
      }
    }
  }

  Map<DateTime, List<Task>> _getEvents() {
    Map<DateTime, List<Task>> events = {};
    for (var task in _tasks) {
      if (task.endDate != null && task.endDate!.isNotEmpty) {
        try {
          final eventDate = DateTime.parse(task.endDate!);
          final normalizedDate = DateTime(eventDate.year, eventDate.month, eventDate.day);
          if (!events.containsKey(normalizedDate)) {
            events[normalizedDate] = [];
          }
          if (!events[normalizedDate]!.any((t) => t.id == task.id)) {
            events[normalizedDate]!.add(task);
          }
        } catch (e) {
          print('Error parsing endDate for task "${task.task ?? "Unknown"}": ${task.endDate}');
        }
      }
    }
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final events = _getEvents();

    return SafeArea(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: Provider.of<ThemeProvider>(context).backgroundImage,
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
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Task Calendar',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.refresh,
                          color: colorScheme.onSurface,
                          size: 28,
                        ),
                        onPressed: _fetchTasks,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
                    : TableCalendar(
                        firstDay: DateTime.utc(2023, 1, 1),
                        lastDay: DateTime.utc(2025, 12, 31),
                        focusedDay: _focusedDay.isBefore(DateTime.utc(2023, 1, 1)) ||
                                _focusedDay.isAfter(DateTime.utc(2025, 12, 31))
                            ? DateTime.utc(2023, 1, 1)
                            : _focusedDay,
                        calendarFormat: _calendarFormat,
                        selectedDayPredicate: (day) {
                          return isSameDay(_selectedDay, day);
                        },
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
                            _focusedDay = focusedDay;
                          });
                          final normalizedSelectedDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
                          print('Selected day: $normalizedSelectedDay, Events: ${events[normalizedSelectedDay]}');
                          if (events[normalizedSelectedDay] != null && events[normalizedSelectedDay]!.isNotEmpty) {
                            _showTaskDetailsDialog(context, events[normalizedSelectedDay]!);
                          } else {
                            print('No tasks found for $normalizedSelectedDay');
                          }
                        },
                        onFormatChanged: (format) {
                          setState(() {
                            _calendarFormat = format;
                          });
                        },
                        eventLoader: (day) {
                          return events[DateTime(day.year, day.month, day.day)] ?? [];
                        },
                        calendarStyle: CalendarStyle(
                          markerDecoration: BoxDecoration(
                            color: colorScheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          outsideDaysVisible: false,
                          defaultTextStyle: textTheme.bodyMedium!,
                          weekendTextStyle: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        headerStyle: HeaderStyle(
                          formatButtonTextStyle: textTheme.labelLarge!.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          titleTextStyle: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                          leftChevronIcon: Icon(
                            Icons.chevron_left,
                            color: colorScheme.onSurface,
                          ),
                          rightChevronIcon: Icon(
                            Icons.chevron_right,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
              ),
              if (_selectedDay != null && events[_selectedDay!] != null)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = events[_selectedDay!]![index];
                      return Card(
                        color: colorScheme.surface.withOpacity(0.95),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          title: Text(
                            task.task ?? 'Untitled Task',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            'Due: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(task.endDate!))}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: events[_selectedDay!]!.length,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showTaskDetailsDialog(BuildContext context, List<Task> tasks) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: EdgeInsets.zero,
          content: ClipRRect(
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tasks for ${DateFormat('MMM dd, yyyy').format(_selectedDay!)}',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300, // Added to constrain ListView height
                      width: double.maxFinite,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Card(
                            color: colorScheme.surface.withOpacity(0.95),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.task ?? 'Untitled Task',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.work,
                                        size: 16,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        task.project ?? 'No Project',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.flag,
                                        size: 16,
                                        color: _getPriorityColor(task.priority),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        task.priority ?? 'No Priority',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: _getPriorityColor(task.priority),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 16,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        task.assignee.isNotEmpty ? task.assignee : 'Unassigned',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'End Date: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(task.endDate!))}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Close',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPriorityColor(String? priority) {
    final colorScheme = Theme.of(context).colorScheme;
    if (priority == null || priority.isEmpty) {
      return colorScheme.onSurfaceVariant;
    }
    switch (priority.toLowerCase()) {
      case 'highest':
        return colorScheme.error;
      case 'high':
        return colorScheme.errorContainer;
      case 'medium':
        return colorScheme.tertiary;
      case 'low':
        return colorScheme.secondary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}