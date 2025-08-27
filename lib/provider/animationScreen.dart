import 'dart:ui'; // Required for BackdropFilter
import 'package:flutter/material.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/screen/task_model.dart';
import 'package:neverdone/provider/theme_provider.dart';

class CustomToast {
  static void show({
    required BuildContext context, // Added context for theme access
    required String message,
    Color? backgroundColor, // Optional, defaults to theme's error
    Color? textColor, // Optional, defaults to theme's onPrimary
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

class AnimatedMessageDialog extends StatefulWidget {
  final String taskId;
  final String username;
  final Function(Comment) onCommentAdded;

  const AnimatedMessageDialog({
    super.key,
    required this.taskId,
    required this.username,
    required this.onCommentAdded,
  });

  @override
  State<AnimatedMessageDialog> createState() => _AnimatedMessageDialogState();
}

class _AnimatedMessageDialogState extends State<AnimatedMessageDialog> {
  final TextEditingController _commentController = TextEditingController();
  bool isLoading = false;

  Future<void> _addComment() async {
    if (_commentController.text.isEmpty) {
      CustomToast.show(
        context: context,
        message: 'Comment cannot be empty',
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final apiServices = ApiServices();
      final response = await apiServices.addComment(
        widget.taskId,
        widget.username,
        _commentController.text,
      );

      if (response['success'] == true) {
        final commentJson = response['comment'] as Map<String, dynamic>;
        final comment = Comment.fromJson(commentJson);
        widget.onCommentAdded(comment);
        CustomToast.show(
          context: context,
          message: 'Comment added successfully',
          backgroundColor: Theme.of(context).colorScheme.primary, // Success color
        );
        Navigator.pop(context);
      } else {
        CustomToast.show(
          context: context,
          message: response['message'] ?? 'Failed to add comment',
        );
      }
    } catch (e) {
      CustomToast.show(
        context: context,
        message: 'Error adding comment: $e',
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
              color: colorScheme.surface.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.outlineVariant.withOpacity(0.3),
              ),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add Comment',
                  style: textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    labelText: 'Comment',
                    labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colorScheme.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                  ),
                  style: TextStyle(color: colorScheme.onSurface),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: textTheme.labelLarge!.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: isLoading ? null : _addComment,
                      child: isLoading
                          ? CircularProgressIndicator(
                              color: colorScheme.primary,
                            )
                          : Text(
                              'Submit',
                              style: textTheme.labelLarge!.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}