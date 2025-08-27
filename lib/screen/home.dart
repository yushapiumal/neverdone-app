import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/provider/animationScreen.dart' hide ApiServices;
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/edit_task.dart';
import 'package:neverdone/screen/task_model.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class CustomToast {
  static void show({
    required BuildContext context,
    required String message,
    Color? backgroundColor,
    Color? textColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: textColor ?? colorScheme.onPrimary),
        ),
        backgroundColor: backgroundColor ?? colorScheme.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class MainScreenContent extends StatefulWidget {
  final String username;
  final List<Task> tasks;
  final Function(Task) onTaskUpdated;
  final int taskCount;

  const MainScreenContent({
    super.key,
    required this.username,
    required this.tasks,
    required this.onTaskUpdated,
    required this.taskCount,
  });

  @override
  State<MainScreenContent> createState() => _MainScreenContentState();
}

class _MainScreenContentState extends State<MainScreenContent> with TickerProviderStateMixin {
  String _selectedStatus = 'All';
  final _commentController = TextEditingController();
  String _sortBy = 'none';
  final GlobalKey _sortIconKey = GlobalKey();
  final Map<String, bool> _showComments = {};
  final Map<String, bool> _isLoadingComments = {};
  final Map<String, bool> _hasLoadedComments = {};
  late List<AnimationController> _animationControllers;
  late List<Animation<Offset>> _slideAnimations;
  final Map<String, bool> _animatedTasks = {};
  bool _showPriorityText = false;
  bool _showWelcomeCard = true;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _logUniqueStatuses();
    _initAnimations();
  }

  Future<void> _initializeNotifications() async {
    try {
      final colorScheme = Theme.of(context).colorScheme;
      await AwesomeNotifications().initialize(
        null,
        [
          NotificationChannel(
            channelGroupKey: 'task_channel_group',
            channelKey: 'task_channel',
            channelName: 'Task Notifications',
            channelDescription: 'Notifications for task updates',
            defaultColor: colorScheme.primary,
            ledColor: colorScheme.onPrimary,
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
      print('Notification channel initialized in MainScreenContent');
      await Future.delayed(const Duration(milliseconds: 500));

      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications(
          channelKey: 'task_channel',
        );
      }
    } catch (e) {
      print('Error initializing notification channel: $e');
      CustomToast.show(
        context: context,
        message: 'Failed to initialize notification channel',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    }
  }

  Future<void> _showNotification(BuildContext context, {int taskCount = 0}) async {
    try {
      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications(
          channelKey: 'task_channel',
        );
        isAllowed = await AwesomeNotifications().isNotificationAllowed();
        if (!isAllowed) {
          print('Notification permission denied');
          CustomToast.show(
            context: context,
            message: 'Notification permission denied',
          );
          return;
        }
      }

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch % 10000,
          channelKey: 'task_channel',
          title: 'Task Reminder',
          body: taskCount > 0 ? 'You have $taskCount tasks to review!' : 'Check your tasks!',
          payload: {'type': 'task_reminder'},
          notificationLayout: NotificationLayout.Default,
          category: NotificationCategory.Reminder,
        ),
      );
      print('Foreground notification sent successfully');
    } catch (e) {
      print('Error sending notification: $e');
      CustomToast.show(
        context: context,
        message: 'Failed to send notification: $e',
      );
    }
  }

  void _initAnimations() {
    _animationControllers = [];
    _slideAnimations = [];
    for (int i = 0; i < widget.tasks.length; i++) {
      final taskId = widget.tasks[i].id;
      if (_animatedTasks[taskId] == true) continue;
      final controller = AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      );
      final animation = Tween<Offset>(
        begin: const Offset(-1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
      _animationControllers.add(controller);
      _slideAnimations.add(animation);
      _animatedTasks[taskId] = true;
      Future.delayed(Duration(milliseconds: i * 100), () {
        if (mounted) {
          controller.forward();
        }
      });
    }
  }

  @override
  void didUpdateWidget(MainScreenContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tasks != widget.tasks || oldWidget.tasks.length != widget.tasks.length) {
      _disposeAnimations();
      _animatedTasks.clear();
      _initAnimations();
    }
  }

  void _disposeAnimations() {
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    _animationControllers.clear();
    _slideAnimations.clear();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _disposeAnimations();
    super.dispose();
  }

  void _onStatusTapped(String status) {
    setState(() {
      _selectedStatus = status;
      print('Selected status: $status');
      _disposeAnimations();
      _animatedTasks.clear();
      _initAnimations();
    });
  }

  void _logUniqueStatuses() {
    final statuses = widget.tasks.map((task) => task.status).toSet().toList();
    print('Unique task statuses: $statuses');
  }

  List<Task> _getFilteredTasks() {
    List<Task> filteredTasks;
    if (_selectedStatus == 'All') {
      filteredTasks = widget.tasks;
    } else {
      switch (_selectedStatus) {
        case 'TO DO':
          filteredTasks = widget.tasks
              .where((task) => task.status.toLowerCase() == 'todo' || task.status.toLowerCase() == 'pending')
              .toList();
          break;
        case 'In Progress':
          filteredTasks = widget.tasks
              .where((task) => task.status.toLowerCase() == 'inprogress')
              .toList();
          break;
        case 'ON HOLD':
          filteredTasks = widget.tasks
              .where((task) => task.status.toLowerCase() == 'onhold')
              .toList();
          break;
        case 'DONE':
          filteredTasks = widget.tasks
              .where((task) => task.status.toLowerCase() == 'done' || task.status.toLowerCase() == 'completed')
              .toList();
          break;
        default:
          filteredTasks = widget.tasks;
      }
    }

    if (_sortBy == 'date' && filteredTasks.isNotEmpty) {
      filteredTasks.sort((a, b) {
        if (a.endDate == null || b.endDate == null) return 0;
        try {
          return DateTime.parse(a.endDate!).compareTo(DateTime.parse(b.endDate!));
        } catch (e) {
          print('Error parsing dates for sorting: $e');
          return 0;
        }
      });
    } else if (_sortBy == 'priority' && filteredTasks.isNotEmpty) {
      final priorityOrder = {'highest': 1, 'high': 2, 'medium': 3, 'low': 4};
      filteredTasks.sort((a, b) {
        final aPriority = priorityOrder[a.priority.toLowerCase()] ?? 5;
        final bPriority = priorityOrder[b.priority.toLowerCase()] ?? 5;
        return aPriority.compareTo(bPriority);
      });
    }

    print('Filtered tasks: ${filteredTasks.map((t) => t.id).toList()}');
    return filteredTasks;
  }

  Map<String, int> _getStatusCounts() {
    final counts = {
      'TO DO': widget.tasks
          .where((task) => task.status.toLowerCase() == 'todo' || task.status.toLowerCase() == 'pending')
          .length,
      'In Progress': widget.tasks
          .where((task) => task.status.toLowerCase() == 'inprogress')
          .length,
      'ON HOLD': widget.tasks
          .where((task) => task.status.toLowerCase() == 'onhold')
          .length,
      'DONE': widget.tasks
          .where((task) => task.status.toLowerCase() == 'done' || task.status.toLowerCase() == 'completed')
          .length,
    };
    print('Status counts: $counts');
    return counts;
  }

  String _getDisplayStatus(String status) {
    switch (status.toLowerCase()) {
      case 'todo':
      case 'pending':
        return 'TO DO';
      case 'inprogress':
        return 'In Progress';
      case 'onhold':
        return 'ON HOLD';
      case 'done':
      case 'completed':
        return 'DONE';
      default:
        return status;
    }
  }

  Future<void> _fetchTaskComments(String taskId, {Comment? newComment}) async {
    print('Fetching comments for task $taskId, newComment: ${newComment?.text}, current comments: ${widget.tasks.firstWhere((t) => t.id == taskId, orElse: () => Task(id: '', task: '', client: '', tenant: '', project: '', priority: '', assigner: '', assignee: '', status: '', archived: false, startDate: '', notes: '', dependencies: [], created: '', createdBy: '', comments: [], subtasks: [], activity: [], updated: '')).comments.map((c) => c.text).toList()}');
    setState(() {
      _isLoadingComments[taskId] = true;
    });
    try {
      final apiServices = ApiServices();
      final updatedTask = await apiServices.getTaskById(taskId);
      print('Fetched task $taskId with ${updatedTask.comments.length} comments: ${updatedTask.comments.map((c) => c.text).toList()}');
      widget.onTaskUpdated(updatedTask);
      setState(() {
        _isLoadingComments[taskId] = false;
        _showComments[taskId] = true;
        _hasLoadedComments[taskId] = true;
      });
    } catch (e) {
      print('Error fetching comments for task $taskId: $e');
      final task = widget.tasks.firstWhere(
        (t) => t.id == taskId,
        orElse: () => Task(
          id: taskId,
          task: '',
          client: '',
          tenant: '',
          project: '',
          priority: '',
          assigner: '',
          assignee: '',
          status: '',
          archived: false,
          startDate: '',
          notes: '',
          dependencies: [],
          created: '',
          createdBy: '',
          comments: [],
          subtasks: [],
          activity: [],
          updated: '',
        ),
      );
      if (newComment != null) {
        final updatedTask = Task(
          id: task.id,
          task: task.task,
          client: task.client,
          tenant: task.tenant,
          project: task.project,
          priority: task.priority,
          assigner: task.assigner,
          assignee: task.assignee,
          status: task.status,
          archived: task.archived,
          archivedBy: task.archivedBy,
          archivedDate: task.archivedDate,
          startDate: task.startDate,
          endDate: task.endDate,
          notes: task.notes,
          dependencies: task.dependencies,
          created: task.created,
          createdBy: task.createdBy,
          comments: [...task.comments, newComment],
          subtasks: task.subtasks,
          activity: task.activity,
          updated: task.updated,
        );
        widget.onTaskUpdated(updatedTask);
        print('Locally updated task $taskId with new comment: ${newComment.text}');
      }
      setState(() {
        _isLoadingComments[taskId] = false;
        _showComments[taskId] = true;
        _hasLoadedComments[taskId] = true;
      });
      CustomToast.show(
        context: context,
        message: e.toString().contains('403') ? 'Authentication error: Please log in again' : 'Failed to load latest comments: $e',
      );
    }
  }

  void _showMessageDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AnimatedMessageDialog(
          taskId: task.id,
          username: widget.username,
          onCommentAdded: (Comment comment) async {
            await _fetchTaskComments(task.id, newComment: comment);
          },
        );
      },
    );
  }

  void _showEditTaskScreen(BuildContext context, Task task) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => EditTaskScreen(
          task: task,
          username: widget.username,
          onTaskUpdated: widget.onTaskUpdated,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(-1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  Widget buildTaskCard(BuildContext context, Task task, int index) {
    final bool showComments = _showComments[task.id] ?? false;
    final bool isLoadingComments = _isLoadingComments[task.id] ?? false;
    final bool hasLoadedComments = _hasLoadedComments[task.id] ?? false;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    print('Building task card ${task.id}, showComments: $showComments, comments: ${task.comments.map((c) => c.text).toList()}');

    return SlideTransition(
      position: index < _slideAnimations.length ? _slideAnimations[index] : _slideAnimations[0],
      child: Column(
        children: [
          Slidable(
            key: ValueKey(task.id),
            startActionPane: ActionPane(
              motion: const DrawerMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) {
                    _showMessageDialog(context, task);
                  },
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.onSurface,
                  icon: Icons.comment,
                  label: 'Comment',
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
              ],
            ),
            endActionPane: ActionPane(
              motion: const DrawerMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) {
                    _showEditTaskScreen(context, task);
                  },
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.onSurface,
                  icon: Icons.edit,
                  label: 'Edit Task',
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ],
            ),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.1)),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Colors.transparent,
                    child: Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: Text(
                              task.task.isNotEmpty ? task.task : 'Untitled Task',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              'Status: ${_getDisplayStatus(task.status)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: _getStatusColor(task.status),
                              ),
                            ),
                            onTap: () => _showTaskDetailsDialog(context, task),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _showPriorityText = !_showPriorityText;
                              });
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.flag,
                                  size: 16,
                                  color: _getPriorityColor(task.priority),
                                ),
                                if (_showPriorityText) ...[
                                  const SizedBox(width: 4),
                                  Text(
                                    task.priority.isNotEmpty ? task.priority : 'No Priority',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: _getPriorityColor(task.priority),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: isLoadingComments
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colorScheme.primary,
                                  ),
                                )
                              : Icon(
                                  Icons.comment,
                                  color: colorScheme.primary,
                                  size: 24,
                                ),
                          onPressed: () {
                            setState(() {
                              if (showComments) {
                                _showComments[task.id] = false;
                                print('Closed comment section for task ${task.id}');
                              } else if (hasLoadedComments) {
                                _showComments[task.id] = true;
                                print('Showing cached comments for task ${task.id}');
                              } else {
                                _fetchTaskComments(task.id);
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showComments) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.surface.withOpacity(0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comments',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (task.comments.isEmpty)
                    Text(
                      'No comments available',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    )
                  else
                    ...task.comments.map((comment) {
                      final authorInitial = comment.author.isNotEmpty ? comment.author[0].toUpperCase() : '?';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: colorScheme.primary,
                                child: Text(
                                  authorInitial,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                comment.author.isNotEmpty ? comment.author : 'Unknown',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            comment.text,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Divider(color: colorScheme.outlineVariant),
                        ],
                      );
                    }).toList(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _showComments[task.id] = false;
                            print('Closed comment section for task ${task.id}');
                          });
                        },
                        child: Text(
                          'Close',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _showMessageDialog(context, task),
                        child: Text(
                          'Add Comment',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _getOverdueCount() {
    return widget.tasks.where((task) {
      if (task.endDate == null || task.endDate!.isEmpty) return false;
      try {
        return DateTime.parse(task.endDate!).isBefore(DateTime.now());
      } catch (e) {
        print('Invalid endDate for task ${task.id}: $e');
        return false;
      }
    }).length;
  }

  Widget _buildStatItem(String label, String value, Color color) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilter(String status, Color color) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    bool isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(status, style: textTheme.labelLarge?.copyWith(
          color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface.withOpacity(0.8),
        )),
        selected: isSelected,
        onSelected: (selected) => _onStatusTapped(status),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface.withOpacity(0.8),
        ),
        backgroundColor: colorScheme.surface.withOpacity(0.8),
        selectedColor: color.withOpacity(0.9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? color : colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
    );
  }

  void _showTaskDetailsDialog(BuildContext context, Task task) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colorScheme.surface.withOpacity(0.95),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            task.task.isNotEmpty ? task.task : 'Untitled Task',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.work,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.project.isNotEmpty ? task.project : 'No Project',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.flag,
                      size: 16,
                      color: _getPriorityColor(task.priority),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.priority.isNotEmpty ? task.priority : 'No Priority',
                      style: textTheme.bodyMedium?.copyWith(
                        color: _getPriorityColor(task.priority),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.assignee.isNotEmpty ? task.assignee : 'Unassigned',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Start Date: ${task.startDate.isNotEmpty ? task.startDate : 'Not set'}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.event,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'End Date: ${task.endDate?.isNotEmpty == true ? task.endDate : 'Not set'}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.note,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Notes: ${task.notes.isNotEmpty ? task.notes : 'No notes'}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.business,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Client: ${task.client.isNotEmpty ? task.client : 'Not specified'}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'todo':
      case 'pending':
        return colorScheme.secondary;
      case 'inprogress':
        return colorScheme.tertiary;
      case 'onhold':
        return colorScheme.error;
      case 'done':
      case 'completed':
        return colorScheme.primary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  Color _getPriorityColor(String priority) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (priority.toLowerCase()) {
      case 'highest':
        return colorScheme.error;
      case 'high':
        return colorScheme.errorContainer;
      case 'medium':
        return colorScheme.tertiary;
      case 'low':
        return colorScheme.primary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  void _showSortMenu(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final RenderBox? renderBox = _sortIconKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final position = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;

      showMenu(
        context: context,
        position: RelativeRect.fromLTRB(
          position.dx,
          position.dy + size.height,
          position.dx + size.width,
          position.dy,
        ),
        items: [
          PopupMenuItem<String>(
            value: 'date',
            child: Text(
              'Sort by End Date',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
          PopupMenuItem<String>(
            value: 'priority',
            child: Text(
              'Sort by Priority',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ).then((value) {
        if (value != null) {
          setState(() {
            _sortBy = value;
            print('Sorting by: $value');
            _disposeAnimations();
            _animatedTasks.clear();
            _initAnimations();
          });
        }
      });
    }
  }

  void _onScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      setState(() {
        _showWelcomeCard = notification.metrics.pixels <= 50;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final statusCounts = _getStatusCounts();
    final filteredTasks = _getFilteredTasks();

    return 
     Stack(
        children: [
          Container(
            decoration: BoxDecoration(image: themeProvider.backgroundImage),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surface.withOpacity(0.3),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withOpacity(0.2),
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ),
          Column(
            
            children: [
              SizedBox(height:40),
              AnimatedOpacity(
                
                opacity: _showWelcomeCard ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: _showWelcomeCard
                    ? Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                      
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withOpacity(0.75),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.shadow.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome back,',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurface.withOpacity(0.8),
                                      ),
                                    ),
                                    Container(
                                      margin: const EdgeInsets.only(left: 20),
                                      child: Text(
                                        widget.username,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.notifications,
                                    color: colorScheme.onSurface,
                                    size: 28,
                                  ),
                                  onPressed: () => _showNotification(context, taskCount: widget.taskCount),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colorScheme.surface.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.outlineVariant.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildStatItem(
                                    'ACTIVE',
                                    '${statusCounts['TO DO']! + statusCounts['In Progress']!}',
                                    colorScheme.secondary,
                                  ),
                                  _buildStatItem(
                                    'COMPLETED',
                                    '${statusCounts['DONE']}',
                                    colorScheme.primary,
                                  ),
                                  _buildStatItem(
                                    'OVERDUE',
                                    '${_getOverdueCount()}',
                                    colorScheme.error,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: colorScheme.outlineVariant.withOpacity(0.2),
                            ),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildStatusFilter('All', colorScheme.primary),
                                _buildStatusFilter('TO DO', colorScheme.secondary),
                                _buildStatusFilter('In Progress', colorScheme.tertiary),
                                _buildStatusFilter('ON HOLD', colorScheme.error),
                                _buildStatusFilter('DONE', colorScheme.primary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height:15),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Task List',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          key: _sortIconKey,
                          icon: Icon(
                            Icons.sort,
                            color: colorScheme.onSurface,
                            size: 24,
                          ),
                          onPressed: () => _showSortMenu(context),
                        ),
                      ],
                    ),
                    
                  ],
                ),
              ),
              Expanded(
                // child: NotificationListener<ScrollNotification>(
                //   onNotification: (scrollNotification) {
                //     _onScroll(scrollNotification);
                //     return true;
                //   },
                  child: filteredTasks.isEmpty
                      ? Center(
                          child: Text(
                            'No tasks in this category',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            print('Rendering task: ${task.task}, Status: ${task.status}, Comments: ${task.comments.length}');
                            return index < _slideAnimations.length
                                ? buildTaskCard(context, task, index)
                                : buildTaskCard(context, task, 0);
                          },
                        ),
                ),
             // ),
            ],
          ),
        ],
      );
    
  }
}