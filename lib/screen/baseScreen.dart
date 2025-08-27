import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:neverdone/screen/home.dart';
import 'package:provider/provider.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/all_project.dart';
import 'package:neverdone/screen/calander.dart';
import 'package:neverdone/screen/create_task.dart';
import 'package:neverdone/screen/Login.dart';
import 'package:neverdone/screen/edit_profile.dart';
import 'package:neverdone/screen/profile_screen.dart';
import 'package:neverdone/screen/setting.dart';
import 'package:neverdone/screen/task_for_status.dart';
import 'package:neverdone/screen/task_model.dart';

class BaseScreen extends StatefulWidget {
  final String username;

  const BaseScreen({super.key, required this.username});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Task> tasks = [];
  bool isLoading = false;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      MainScreenContent(
        username: widget.username,
        tasks: tasks,
        onTaskUpdated: _onTaskUpdated,
        taskCount: tasks.length, // Use dynamic task count
      ),
      CalendarScreen(username: widget.username),
      AddTaskModal(
        username: widget.username,
        onTaskAdded: _onTaskAdded,
      ),
      ProfileScreen(username: widget.username),
    ];
    loadTasks();
  }

  Future<void> loadTasks() async {
    setState(() {
      isLoading = true;
    });
    try {
      final fetchedTasks = await ApiServices.getTask();
      print('Fetched tasks: ${fetchedTasks.map((t) => "${t.id}: ${t.comments.map((c) => c.text).toList()}").toList()}');
      setState(() {
        tasks = fetchedTasks;
        isLoading = false;
        _screens = [
          MainScreenContent(
            username: widget.username,
            tasks: tasks,
            onTaskUpdated: _onTaskUpdated,
            taskCount: tasks.length, // Update task count
          ),
          CalendarScreen(username: widget.username),
          AddTaskModal(
            username: widget.username,
            onTaskAdded: _onTaskAdded,
          ),
          ProfileScreen(username: widget.username),
        ];
      });
    } catch (e) {
      print('Error in loadTasks: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load tasks: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _onTaskAdded(Task newTask) {
    setState(() {
      tasks.add(newTask);
      _screens[0] = MainScreenContent(
        username: widget.username,
        tasks: tasks,
        onTaskUpdated: _onTaskUpdated,
        taskCount: tasks.length,
      );
      print('Added new task ${newTask.id} with comments: ${newTask.comments.map((c) => c.text).toList()}');
    });
  }

  void _onTaskUpdated(Task updatedTask) {
    setState(() {
      tasks = tasks.map((t) => t.id == updatedTask.id ? updatedTask : t).toList();
      _screens[0] = MainScreenContent(
        username: widget.username,
        tasks: tasks,
        onTaskUpdated: _onTaskUpdated,
        taskCount: tasks.length,
      );
      print('Updated task ${updatedTask.id} with ${updatedTask.comments.length} comments: ${updatedTask.comments.map((c) => c.text).toList()}');
    });
  }

  void _onItemTapped(int index) {
    if (index == 4) {
      _scaffoldKey.currentState?.openEndDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent, // Allow background image to show
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            decoration: BoxDecoration(
              image: themeProvider.backgroundImage,
            ),
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
                : IndexedStack(index: _selectedIndex, children: _screens),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      endDrawer: _buildDrawer(context),
    );
  }

  Widget _buildBottomNavigationBar() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surface.withOpacity(0.8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: colorScheme.outlineVariant.withOpacity(0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    Icons.home,
                    'Home',
                    0,
                    colorScheme.primary,
                  ),
                  _buildNavItem(
                    Icons.calendar_today,
                    'Calendar',
                    1,
                    colorScheme.secondary,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: _buildNavItem(
                      Icons.add_circle_outline,
                      'Add',
                      2,
                      colorScheme.primary,
                      isElevated: true,
                    ),
                  ),
                  _buildNavItem(
                    Icons.person,
                    'Profile',
                    3,
                    colorScheme.tertiary,
                  ),
                  _buildNavItem(
                    Icons.menu,
                    'Menu',
                    4,
                    colorScheme.error,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    Color color, {
    bool isElevated = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: isElevated
            ? const EdgeInsets.all(12)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isElevated
              ? (isSelected ? color : colorScheme.surface)
              : (isSelected ? color.withOpacity(0.2) : Colors.transparent),
          shape: isElevated ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isElevated ? null : BorderRadius.circular(20),
          border: isElevated ? Border.all(color: colorScheme.outline, width: 2) : null,
          boxShadow: isElevated
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isElevated
                  ? (isSelected ? colorScheme.onPrimary : colorScheme.onSurface)
                  : (isSelected ? color : colorScheme.onSurfaceVariant),
              size: isElevated ? 30 : 24,
            ),
            if (!isElevated) ...[
              const SizedBox(height: 4),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: isSelected ? color : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      width: MediaQuery.of(context).size.width * 0.75,
      child: Drawer(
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
                  ),
                ),
              ),
            ),
            Column(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.username,
                            style: textTheme.headlineSmall?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Last login: ${DateTime.now().toLocal().toString().split('.')[0]}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: colorScheme.onSurface,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildDrawerItem(
                        'Settings',
                        colorScheme.secondary,
                        Icons.settings,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsScreen(username: widget.username),
                            ),
                          );
                        },
                      ),
                      Divider(
                        color: colorScheme.outlineVariant,
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      _buildDrawerItem(
                        'Profile',
                        colorScheme.tertiary,
                        Icons.person,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditProfileScreen(username: widget.username),
                            ),
                          );
                        },
                      ),
                      Divider(
                        color: colorScheme.outlineVariant,
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      _buildDrawerItem(
                        'All Projects',
                        colorScheme.secondary,
                        Icons.work,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyProjectsScreen(username: widget.username),
                            ),
                          );
                        },
                      ),
                      Divider(
                        color: colorScheme.outlineVariant,
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      _buildDrawerItem(
                        'Logout',
                        colorScheme.error,
                        Icons.logout,
                        () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    String title,
    Color iconColor,
    IconData icon,
    VoidCallback onTap,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: colorScheme.surface.withOpacity(0.95),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurface,
            fontSize: 16,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}