// import 'package:flutter/material.dart';
// import 'package:tasktracker_app/screen/all_project.dart';
// import 'package:tasktracker_app/screen/calander.dart';
// import 'package:tasktracker_app/screen/create_task.dart';
// import 'package:tasktracker_app/screen/Login.dart';
// import 'package:tasktracker_app/screen/home.dart';
// import 'package:tasktracker_app/screen/profile_screen.dart';
// import 'package:tasktracker_app/screen/setting.dart';
// import 'package:tasktracker_app/screen/task_for_status.dart';
// import 'package:tasktracker_app/screen/task_model.dart';
// import 'package:tasktracker_app/component/taskColors.dart';
// import 'package:tasktracker_app/component/taskText.dart';

// class BaseScreen extends StatefulWidget {
//   final String username;

//   const BaseScreen({super.key, required this.username});

//   @override
//   State<BaseScreen> createState() => _BaseScreenState();
// }

// class _BaseScreenState extends State<BaseScreen> {
//   int _selectedIndex = 0;
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

//   // List of screens to display
//   late List<Widget> _screens;
//   bool _isExpanded = false;

//   void _toggleFab() {
//     setState(() {
//       _isExpanded = !_isExpanded;
//     });
//   }

//   // Sample tasks (move this to a data provider or state management if needed)
//   final List<Task> tasks = [
//     Task(
//       id: '1',
//       task: 'Design Review',
//       project: 'Mobile App',
//       status: 'TO DO',
//       priority: 'High',
//       endDate: '2025-12-15',
//       assigner: 'Manager',
//       assignee: 'John Doe',
//       startDate: '2025-12-01',
//       notes: 'Review the design thoroughly.',
//       client: 'ABC Corp',
//     ),
//     Task(
//       id: '2',
//       task: 'API Integration',
//       project: 'Backend',
//       status: 'In Progress',
//       priority: 'Medium',
//       endDate: '2025-12-10',
//       assigner: '',
//       assignee: '',
//       startDate: '',
//       notes: '',
//       client: '',
//     ),
//     Task(
//       id: '3',
//       task: 'User Testing',
//       project: 'UX Research',
//       status: 'ON HOLD',
//       priority: 'Low',
//       endDate: '2025-12-05',
//       assigner: 'UX Lead',
//       assignee: 'Jane Smith',
//       startDate: '2025-11-20',
//       notes: 'Conduct thorough user testing.',
//       client: 'XYZ Corp',
//     ),
//     Task(
//       id: '5',
//       task: 'Documentation',
//       project: 'Backend',
//       status: 'DONE',
//       priority: 'Medium',
//       endDate: '2025-07-08',
//       assigner: 'Project Manager',
//       assignee: 'Emily Davis',
//       startDate: '2025-06-25',
//       notes: 'Prepare detailed backend documentation.',
//       client: 'DEF Corp',
//     ),
//     Task(
//       id: '6',
//       task: 'Documentation',
//       project: 'Backend',
//       status: 'DONE',
//       priority: 'Medium',
//       endDate: '2025-12-08',
//       assigner: 'Project Manager',
//       assignee: 'Emily Davis',
//       startDate: '2025-11-25',
//       notes: 'Prepare detailed backend documentation.',
//       client: 'DEF Corp',
//     ),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _screens = [
//       MainScreenContent(username: widget.username, tasks: tasks), // Home screen content
//       CalendarScreen(tasks: tasks), // Calendar screen
//       AddTaskModal(
//         username: widget.username,
//         onTaskAdded: (Task newTask) {
//           setState(() {
//             tasks.add(newTask);
//           });
//         },
//       ), // Add task screen
//       ProfileScreen(username: widget.username), // Profile screen
//       Container(), // Placeholder for menu (handled by drawer)
//     ];
//   }

//   void _onItemTapped(int index) {
//     if (index == 4) {
//       _scaffoldKey.currentState?.openEndDrawer();
//     } else {
//       setState(() {
//         _selectedIndex = index;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey,
//       backgroundColor: AppColors.background,
//       endDrawer: _buildDrawer(context),
//       body: IndexedStack(
//         index: _selectedIndex,
//         children: _screens,
//       ),
//       bottomNavigationBar: _buildBottomNavigationBar(),
//     );
//   }

//   Widget _buildBottomNavigationBar() {
//     return Container(
//       height: 80,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadow,
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Stack(
//         alignment: Alignment.bottomCenter,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildNavItem(Icons.home, 'Home', 0, AppColors.primary),
//               _buildNavItem(Icons.calendar_today, 'Calendar', 1, AppColors.secondary),
//               const SizedBox(width: 60), // Space for FAB
//               _buildNavItem(Icons.person, 'Profile', 3, AppColors.warning),
//               _buildNavItem(Icons.menu, 'Menu', 4, AppColors.error),
//             ],
//           ),
//           Positioned(
//             bottom: 20, // Adjust this value to position the FAB correctly
//             child: Column(
//               mainAxisSize: MainAxisSize.min, // Ensure column only takes needed space
//               children: [
//                 if (_isExpanded) ...[
//                   // Add subtle animation for appearance/disappearance
//                   AnimatedOpacity(
//                     opacity: _isExpanded ? 1.0 : 0.0,
//                     duration: const Duration(milliseconds: 200),
//                     child: _buildMiniAction(Icons.add, 'Add Task', () {
//                       setState(() {
//                         _selectedIndex = 2; // AddTaskModal
//                         _isExpanded = false;
//                       });
//                     }),
//                   ),
//                   const SizedBox(height: 10),
//                   AnimatedOpacity(
//                     opacity: _isExpanded ? 1.0 : 0.0,
//                     duration: const Duration(milliseconds: 200),
//                     child: _buildMiniAction(Icons.update, 'Update Task', () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('Update Task Clicked')),
//                       );
//                       setState(() => _isExpanded = false);
//                     }),
//                   ),
//                   const SizedBox(height: 10),
//                 ],
//                 FloatingActionButton(
//                   backgroundColor: Colors.orange, // Keep consistent with your design
//                   elevation: 8,
//                   onPressed: _toggleFab,
//                   child: Icon(
//                     _isExpanded ? Icons.close : Icons.keyboard_arrow_up,
//                     color: Colors.white, // Ensure icon color contrasts
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMiniAction(IconData icon, String label, VoidCallback onPressed) {
//     return Column(
//       children: [
//         FloatingActionButton(
//           heroTag: label,
//           mini: true,
//           onPressed: onPressed,
//           backgroundColor: AppColors.primaryLight, // Example: a distinct color for mini-FABs
//           child: Icon(icon, color: AppColors.textOnPrimary), // Ensure icon is visible
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             color: AppColors.textPrimary, // Ensure label text is visible
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildNavItem(
//     IconData icon,
//     String label,
//     int index,
//     Color color, {
//     bool isFab = false,
//   }) {
//     bool isSelected = _selectedIndex == index;

//     return GestureDetector(
//       onTap: () => _onItemTapped(index),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: isFab
//             ? const EdgeInsets.all(12)
//             : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isFab
//               ? (isSelected ? color : Colors.white)
//               : (isSelected ? color.withOpacity(0.2) : Colors.transparent),
//           shape: isFab ? BoxShape.circle : BoxShape.rectangle,
//           borderRadius: isFab ? null : BorderRadius.circular(20),
//           border: isFab
//               ? Border.all(
//                   color: Colors.white,
//                   width: 4,
//                 )
//               : null,
//           boxShadow: isFab && isSelected
//               ? [
//                   BoxShadow(
//                     color: color.withOpacity(0.4),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ]
//               : [],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               color: isFab
//                   ? (isSelected ? Colors.white : AppColors.textSecondary)
//                   : (isSelected ? color : AppColors.textSecondary),
//               size: isFab ? 30 : 24,
//             ),
//             if (!isFab) ...[
//               const SizedBox(height: 4),
//               Text(
//                 label,
//                 style: TextStyles.labelSmall.copyWith(
//                   color: isSelected ? color : AppColors.textSecondary,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawer(BuildContext context) {
//     return Container(
//       width: MediaQuery.of(context).size.width,
//       child: Drawer(
//         child: Container(
//           color: AppColors.surface,
//           child: Column(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [AppColors.primary, AppColors.primaryLight],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: const BorderRadius.vertical(
//                     bottom: Radius.circular(20),
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.username,
//                           style: TextStyles.headlineMedium.copyWith(
//                             color: AppColors.textOnPrimary,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 24,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Last login: ${DateTime.now().toLocal().toString().split('.')[0]}',
//                           style: TextStyles.bodySmall.copyWith(
//                             color: AppColors.textOnPrimary.withOpacity(0.7),
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                     IconButton(
//                       icon: Icon(
//                         Icons.close,
//                         color: AppColors.textOnPrimary,
//                         size: 30,
//                       ),
//                       onPressed: () => Navigator.pop(context),
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: ListView(
//                   padding: EdgeInsets.zero,
//                   children: [
//                     _buildDrawerItem(
//                       'Settings',
//                       AppColors.info,
//                       Icons.settings,
//                       AppColors.info,
//                       () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) =>
//                                 SettingsScreen(username: widget.username),
//                           ),
//                         );
//                       },
//                     ),
//                     Divider(
//                       color: AppColors.divider,
//                       height: 1,
//                       indent: 120,
//                     ),
//                     _buildDrawerItem(
//                       'Profile',
//                       AppColors.warning,
//                       Icons.person,
//                       AppColors.warning,
//                       () {
//                         setState(() {
//                           _selectedIndex = 3; // Switch to Profile screen
//                         });
//                         Navigator.pop(context);
//                       },
//                     ),
//                     Divider(
//                       color: AppColors.divider,
//                       height: 1,
//                       indent: 120,
//                     ),
//                     _buildDrawerItem(
//                       'All Projects',
//                       AppColors.secondary,
//                       Icons.work,
//                       AppColors.secondary,
//                       () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) =>
//                                 AllProjectsScreen(username: widget.username),
//                           ),
//                         );
//                       },
//                     ),
//                     Divider(
//                       color: AppColors.divider,
//                       height: 1,
//                       indent: 120,
//                     ),
//                     _buildDrawerItem(
//                       'Logout',
//                       AppColors.error,
//                       Icons.logout,
//                       AppColors.error,
//                       () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => LoginScreen(),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawerItem(
//     String title,
//     Color color,
//     IconData trailingIcon,
//     Color iconColor,
//     VoidCallback onTap,
//   ) {
//     return ListTile(
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       trailing: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             title,
//             style: TextStyles.titleLarge.copyWith(
//               color: AppColors.textPrimary,
//               fontSize: 16,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Icon(trailingIcon, color: iconColor, size: 40),
//         ],
//       ),
//       onTap: onTap,
//     );
//   }
// }