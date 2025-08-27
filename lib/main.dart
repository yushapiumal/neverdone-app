import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'firebase_options.dart';
import 'package:neverdone/screen/Login.dart';
import 'package:neverdone/screen/baseScreen.dart';
import 'package:neverdone/provider/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize AwesomeNotifications
  await AwesomeNotifications().initialize(
    'resource://drawable/notification_icon', // Specify icon for Android
    [
      NotificationChannel(
        channelGroupKey: 'task_channel_group',
        channelKey: 'task_channel',
        channelName: 'Task Notifications',
        channelDescription: 'Notifications for task updates',
        defaultColor: Colors.blue,
        ledColor: Colors.white,
        importance: NotificationImportance.High,
        playSound: true,
        enableVibration: true,
      ),
    ],
    channelGroups: [
      NotificationChannelGroup(
        channelGroupKey: 'task_channel_group',
        channelGroupName: 'Task Notifications Group',
      ),
    ],
    debug: true,
  );

  // Initialize Workmanager
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true, // Set to false for production
  );

  // Register periodic task
    Workmanager().cancelByUniqueName('task_reminder'); // Ensure no duplicates
  Workmanager().registerPeriodicTask(
    'task_reminder',
    'taskReminderTask',
    frequency: Duration(minutes: 15),
    initialDelay: Duration(seconds: 10),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    constraints: Constraints(
      networkType: NetworkType.connected,
      requiresBatteryNotLow: false,
      requiresCharging: false,
      requiresDeviceIdle: false,
      requiresStorageNotLow: false,
    ),
    tag: 'task_reminder_tag',
  );

  // Initialize NotificationService for FCM
  await NotificationService.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const TaskTrackerApp(),
    ),
  );
}

// Background handler for WorkManager
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      print('Workmanager task started: $task, InputData: $inputData, Time: ${DateTime.now()}');

      // Initialize AwesomeNotifications in the background
      await AwesomeNotifications().initialize(
        'resource://drawable/notification_icon',
        [
          NotificationChannel(
            channelGroupKey: 'task_channel_group',
            channelKey: 'task_channel',
            channelName: 'Task Notifications',
            channelDescription: 'Notifications for task updates',
            defaultColor: Colors.blue,
            ledColor: Colors.white,
            importance: NotificationImportance.High,
            playSound: true,
            enableVibration: true,
          ),
        ],
        channelGroups: [
          NotificationChannelGroup(
            channelGroupKey: 'task_channel_group',
            channelGroupName: 'Task Notifications Group',
          ),
        ],
        debug: true,
      );
      await Future.delayed(const Duration(milliseconds: 500));

      // Run task-specific logic
      if (task == 'taskReminderTask') {
        print('Executing taskReminderTask');
        await NotificationService.checkForUpdates();

        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: DateTime.now().millisecondsSinceEpoch % 10000,
            channelKey: 'task_channel',
            title: 'Task Reminder',
            body: 'Check your tasks for updates!',
            payload: {'type': 'task_reminder'},
            notificationLayout: NotificationLayout.Default,
            category: NotificationCategory.Reminder,
          ),
        );
        print('Background notification sent successfully at ${DateTime.now()}');
      } else {
        print('Unknown task: $task');
      }

      return Future.value(true);
    } catch (e, stackTrace) {
      print('Workmanager task error: $e');
      print('Stack trace: $stackTrace');
      return Future.value(false);
    }
  });
}

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static bool _isInitialized = false; // Prevent duplicate initialization

  static Future<void> init() async {
    if (_isInitialized) {
      print('NotificationService already initialized, skipping');
      return;
    }

    // Request permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('User granted permission: ${settings.authorizationStatus}');

    // Get FCM token
    String? token = await _fcm.getToken();
    print('FCM Token: $token');

    // Initialize AwesomeNotifications for FCM
    await AwesomeNotifications().initialize(
      'resource://drawable/notification_icon',
      [
        NotificationChannel(
          channelGroupKey: 'task_channel_group',
          channelKey: 'task_channel',
          channelName: 'Task Notifications',
          channelDescription: 'Notifications for task updates',
          defaultColor: Colors.blue,
          ledColor: Colors.white,
          importance: NotificationImportance.High,
          playSound: true,
          enableVibration: true,
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: 'task_channel_group',
          channelGroupName: 'Task Notifications Group',
        ),
      ],
      debug: true,
    );
    await Future.delayed(const Duration(milliseconds: 500));

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received message in foreground: ${message.notification?.title}');
      _showNotification(message);
    });

    // Handle when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked!');
      // Navigate to appropriate screen if needed
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    _isInitialized = true;
  }

  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    print('Handling background message: ${message.messageId}');
    await AwesomeNotifications().initialize(
      'resource://drawable/notification_icon',
      [
        NotificationChannel(
          channelGroupKey: 'task_channel_group',
          channelKey: 'task_channel',
          channelName: 'Task Notifications',
          channelDescription: 'Notifications for task updates',
          defaultColor: Colors.blue,
          ledColor: Colors.white,
          importance: NotificationImportance.High,
          playSound: true,
          enableVibration: true,
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: 'task_channel_group',
          channelGroupName: 'Task Notifications Group',
        ),
      ],
      debug: true,
    );
    await Future.delayed(const Duration(milliseconds: 500));
    _showNotification(message);
  }

  static void _showNotification(RemoteMessage message) {
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'task_channel',
        title: message.notification?.title ?? 'Update Available',
        body: message.notification?.body ?? 'Check your tasks!',
        payload: {'type': 'task_update'},
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Reminder,
      ),
    );
  }

  static Future<void> checkForUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    if (token == null) {
      print('No auth token found, skipping update check');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('https://dtbl.go.digitable.io:3004/neverdone/api/tasks?archived=false&unassigned=false'),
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

        if (serverTasks.length > localTasks.length) {
          await AwesomeNotifications().createNotification(
            content: NotificationContent(
              id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
              channelKey: 'task_channel',
              title: 'New Task!',
              body: 'A new task has been added.',
              notificationLayout: NotificationLayout.Default,
              category: NotificationCategory.Reminder,
            ),
          );
        }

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
                  id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                  channelKey: 'task_channel',
                  title: 'Task Updated!',
                  body: 'Task ${serverTask['task']} has been updated.',
                  notificationLayout: NotificationLayout.Default,
                  category: NotificationCategory.Reminder,
                ),
              );
            }
            final serverComments = serverTask['comments']?.length ?? 0;
            final localComments = localTask['comments']?.length ?? 0;
            if (serverComments > localComments) {
              await AwesomeNotifications().createNotification(
                content: NotificationContent(
                  id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                  channelKey: 'task_channel',
                  title: 'New Comment!',
                  body: 'A new comment has been added to ${serverTask['task']}.',
                  notificationLayout: NotificationLayout.Default,
                  category: NotificationCategory.Reminder,
                ),
              );
            }
          }
        }

        await prefs.setString('localTasks', jsonEncode(serverTasks));
        print('Task update check completed successfully');
      } else {
        print('Failed to fetch tasks: ${response.statusCode}');
      }
    } catch (e) {
      print('Error checking for updates: $e');
    }
  }
}

class TaskTrackerApp extends StatelessWidget {
  const TaskTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Task Tracker',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.themeData,
          home: const AuthWrapper(),
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoggedIn = false;
  String? _username;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoggedIn = prefs.getString('authToken') != null;
      _username = prefs.getString('username');
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoggedIn
        ? BaseScreen(username: _username ?? 'User')
        : const LoginScreen();
  }
}