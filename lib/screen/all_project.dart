import 'dart:ui';
import 'dart:convert';
import 'dart:math' as Math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:neverdone/component/taskColors.dart';
import 'package:neverdone/component/taskText.dart';
import 'package:neverdone/provider/theme_provider.dart' hide AppColors;

class MyProjectsScreen extends StatefulWidget {
  final String username;

  const MyProjectsScreen({super.key, required this.username});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> _projects = [];
  bool _isLoadingProjects = true;
  late AnimationController _headerGlowController;
  late Animation<double> _headerGlowAnimation;

  @override
  void initState() {
    super.initState();
    _loadProjects();
    
    _headerGlowController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    
    _headerGlowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _headerGlowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _headerGlowController.dispose();
    super.dispose();
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoadingProjects = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('authToken');
      if (authToken == null) throw Exception('Not authenticated');

      final response = await http.get(
        Uri.parse(
          'https://dtbl.go.digitable.io:3004/neverdone/api/settings/get-projects',
        ),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        final projects = jsonDecode(response.body) as List;
        setState(() {
          _projects = projects.cast<Map<String, dynamic>>().where((project) {
            final contributors = (project['contributors'] as List<dynamic>?) ?? [];
            return contributors.isEmpty || contributors.contains(widget.username);
          }).toList();
          _isLoadingProjects = false;
        });
      } else {
        throw Exception('Failed to load projects');
      }
    } catch (error) {
      setState(() => _isLoadingProjects = false);
      if (mounted) {
        _showFuturisticSnackBar('Failed to load projects: $error');
      }
    }
  }

  void _showFuturisticSnackBar(String message) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.error.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.error.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: colorScheme.error, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getProjectColor(String status, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status.toLowerCase()) {
      case 'completed':
        return colorScheme.secondary; // Green (0xFF66BB6A dark, 0xFF4CAF50 light)
      case 'active':
        return colorScheme.primary; // Blue (0xFF42A5F5 dark, 0xFF1976D2 light)
      case 'onhold':
        return colorScheme.tertiary; // Orange (0xFFFFB300 dark, 0xFFFF9800 light)
      default:
        final colors = [
          colorScheme.primary,
          colorScheme.secondary,
          colorScheme.tertiary,
          colorScheme.primaryContainer,
        ];
        return colors[index % colors.length];
    }
  }

  IconData _getProjectIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'active':
        return Icons.rocket_launch;
      case 'onhold':
        return Icons.pause_circle;
      default:
        return Icons.folder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return SafeArea(
      child: Stack(
        children: [
          // Background with theme provider image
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
          
          CustomScrollView(
            slivers: [
              // Futuristic Header
              SliverToBoxAdapter(
                child: AnimatedBuilder(
                  animation: _headerGlowAnimation,
                  builder: (context, child) {
                    return Container(
                      margin: EdgeInsets.all(16),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorScheme.primary.withOpacity(_headerGlowAnimation.value * 0.8),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(_headerGlowAnimation.value * 0.3),
                            blurRadius: 30,
                            spreadRadius: 0,
                          ),
                          BoxShadow(
                            color: colorScheme.shadow.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Circuit pattern background
                          Positioned.fill(
                            child: CustomPaint(
                              painter: CircuitPainter(
                                color: colorScheme.primary,
                                opacity: _headerGlowAnimation.value * 0.1,
                              ),
                            ),
                          ),
                          
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.dashboard,
                                  color: colorScheme.primary,
                                  size: 24,
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PROJECT MATRIX',
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: colorScheme.primary,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.refresh,
                                    color: colorScheme.primary,
                                    size: 24,
                                  ),
                                  onPressed: _loadProjects,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Projects Grid
              SliverToBoxAdapter(
                child: _isLoadingProjects
                    ? Container(
                        height: 200,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: colorScheme.primary,
                                strokeWidth: 3,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'LOADING PROJECTS...',
                                style: textTheme.titleMedium?.copyWith(
                                  color: colorScheme.primary,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: _projects.asMap().entries.map((entry) {
                            final index = entry.key;
                            final project = entry.value;
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: FuturisticProjectCard(
                                project: project,
                                username: widget.username,
                                color: _getProjectColor(project['status'] ?? '', index),
                                icon: _getProjectIcon(project['status'] ?? ''),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FuturisticProjectCard extends StatefulWidget {
  final Map<String, dynamic> project;
  final String username;
  final Color color;
  final IconData icon;

  const FuturisticProjectCard({
    Key? key,
    required this.project,
    required this.username,
    required this.color,
    required this.icon,
  }) : super(key: key);

  @override
  _FuturisticProjectCardState createState() => _FuturisticProjectCardState();
}

class _FuturisticProjectCardState extends State<FuturisticProjectCard>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _arrowController;
  late AnimationController _hoverController;
  late Animation<double> _glowAnimation;
  late Animation<double> _arrowAnimation;
  late Animation<double> _hoverAnimation;
  
  bool _isExpanded = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    _glowController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _arrowController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );

    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    
    _arrowAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _arrowController, curve: Curves.easeInOut),
    );
    
    _hoverAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    _arrowController.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _toggleCard() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    
    if (_isExpanded) {
      _arrowController.forward();
    } else {
      _arrowController.reverse();
    }
  }

  void _onHover(bool hovered) {
    setState(() {
      _isHovered = hovered;
    });
    
    if (hovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final createdAt = DateTime.parse(widget.project['createdAt'] ?? DateTime.now().toIso8601String());
    final formattedDate = DateFormat('MMM dd').format(createdAt);

    return AnimatedBuilder(
      animation: Listenable.merge([_glowAnimation, _arrowAnimation, _hoverAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _hoverAnimation.value,
          child: MouseRegion(
            onEnter: (_) => _onHover(true),
            onExit: (_) => _onHover(false),
            child: GestureDetector(
              onTap: _toggleCard,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                height: _isExpanded ? 220 : 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: colorScheme.surface.withOpacity(0.95),
                  border: Border.all(
                    color: widget.color.withOpacity(_glowAnimation.value * 0.8),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(_glowAnimation.value * 0.3),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: colorScheme.shadow.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // Circuit pattern background
                      Positioned.fill(
                        child: CustomPaint(
                          painter: CircuitPainter(
                            color: widget.color,
                            opacity: _glowAnimation.value * 0.1,
                          ),
                        ),
                      ),
                      
                      // Main content
                      SingleChildScrollView(
                        physics: ClampingScrollPhysics(),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header row
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: widget.color.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      widget.icon,
                                      color: widget.color,
                                      size: 20,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (widget.project['name'] ?? 'UNNAMED PROJECT').toUpperCase(),
                                          style: textTheme.titleMedium?.copyWith(
                                            color: widget.color,
                                            letterSpacing: 1,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          (widget.project['status'] ?? 'Unknown').toUpperCase(),
                                          style: textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        formattedDate.toUpperCase(),
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Transform.rotate(
                                        angle: _arrowAnimation.value * Math.pi,
                                        child: Icon(
                                          Icons.keyboard_arrow_down,
                                          color: widget.color.withOpacity(0.8),
                                          size: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              
                              SizedBox(height: 12),
                              
                              // Contributors count
                              Row(
                                children: [
                                  Icon(
                                    Icons.people,
                                    color: colorScheme.onSurfaceVariant,
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '${(widget.project['contributors'] as List<dynamic>?)?.length ?? 0} CONTRIBUTORS',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  Spacer(),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: widget.color.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'TAP TO VIEW',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: widget.color,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              
                              // Expanded content
                              if (_isExpanded) ...[
                                SizedBox(height: 12),
                                Container(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Description section
                                      Text(
                                        'DESCRIPTION',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: widget.color,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Container(
                                        child: Text(
                                          widget.project['description']?.isNotEmpty ?? false
                                              ? widget.project['description']
                                              : 'No description available',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurface,
                                            height: 1.2,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      
                                      // Project details row
                                      Row(
                                        children: [
                                          // Contributors section
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'CONTRIBUTORS',
                                                  style: textTheme.labelSmall?.copyWith(
                                                    color: widget.color,
                                                    letterSpacing: 1,
                                                  ),
                                                ),
                                                SizedBox(height: 2),
                                                Text(
                                                  (widget.project['contributors'] as List<dynamic>?)?.isNotEmpty ?? false
                                                      ? '${(widget.project['contributors'] as List<dynamic>).length} members'
                                                      : 'No members',
                                                  style: textTheme.bodySmall?.copyWith(
                                                    color: colorScheme.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          
                                          // Status indicator with progress bar
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  'STATUS',
                                                  style: textTheme.labelSmall?.copyWith(
                                                    color: widget.color,
                                                    letterSpacing: 1,
                                                  ),
                                                ),
                                                SizedBox(height: 2),
                                                Container(
                                                  width: 60,
                                                  height: 3,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(2),
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        widget.color.withOpacity(0.3),
                                                        widget.color,
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      
                                      SizedBox(height: 8),
                                      
                                      // Created date
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.schedule,
                                            color: colorScheme.onSurfaceVariant,
                                            size: 12,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'CREATED: ${DateFormat('MMM dd, yyyy').format(createdAt).toUpperCase()}',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: colorScheme.onSurfaceVariant,
                                              letterSpacing: 0.5,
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
                        ),
                      ),
                      
                      // Hover effect overlay
                      if (_isHovered)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  widget.color.withOpacity(0.1),
                                  Colors.transparent,
                                ],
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
        );
      },
    );
  }
}

// Circuit painter for background patterns
class CircuitPainter extends CustomPainter {
  final Color color;
  final double opacity;

  CircuitPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    for (int i = 0; i < 3; i++) {
      final y = (size.height / 4) * (i + 1);
      path.moveTo(0, y);
      path.lineTo(size.width * 0.3, y);
      path.lineTo(size.width * 0.4, y - 5);
      path.lineTo(size.width * 0.6, y - 5);
      path.lineTo(size.width * 0.7, y);
      path.lineTo(size.width, y);
    }
    
    canvas.drawPath(path, paint);
    
    paint.style = PaintingStyle.fill;
    for (int i = 0; i < 2; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.8, size.height * (0.3 + i * 0.4)), 
        1.5, 
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}