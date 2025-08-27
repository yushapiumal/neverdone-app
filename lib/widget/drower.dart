import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:neverdone/provider/theme_provider.dart';
import 'package:neverdone/screen/Login.dart';
import 'package:neverdone/screen/all_project.dart';
import 'package:neverdone/screen/setting.dart';

class CustomDrawer extends StatelessWidget {
  final String username;
  final ValueChanged<int> onSelectIndex;

  const CustomDrawer({
    Key? key,
    required this.username,
    required this.onSelectIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Drawer(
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
          Container(
            color: colorScheme.surface.withOpacity(0.95),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.primaryContainer],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            username,
                            style: textTheme.headlineMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Last login: ${DateTime.now().toLocal().toString().split('.')[0]}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimary.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: colorScheme.onPrimary,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _buildDrawerItem(
                        context,
                        title: 'Settings',
                        icon: Icons.settings,
                        color: colorScheme.secondary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsScreen(username: username),
                            ),
                          );
                        },
                      ),
                      Divider(color: colorScheme.outlineVariant, height: 1, indent: 120),
                      _buildDrawerItem(
                        context,
                        title: 'Profile',
                        icon: Icons.person,
                        color: colorScheme.tertiary,
                        onTap: () {
                          onSelectIndex(3); // switch to profile screen
                          Navigator.pop(context);
                        },
                      ),
                      Divider(color: colorScheme.outlineVariant, height: 1, indent: 120),
                      _buildDrawerItem(
                        context,
                        title: 'All Projects',
                        icon: Icons.work,
                        color: colorScheme.secondary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyProjectsScreen(username: username),
                            ),
                          );
                        },
                      ),
                      Divider(color: colorScheme.outlineVariant, height: 1, indent: 120),
                      _buildDrawerItem(
                        context,
                        title: 'Logout',
                        icon: Icons.logout,
                        color: colorScheme.error,
                        onTap: () async {
                          try {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: colorScheme.primary,
                                  content: Text(
                                    'Logged out successfully',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: colorScheme.error,
                                  content: Text(
                                    'Error logging out: $e',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onError,
                                    ),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Icon(icon, color: color, size: 40),
      title: Text(
        title,
        style: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}