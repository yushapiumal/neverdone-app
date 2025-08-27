
class Comment {
  final String author;
  final String text;
  final String timestamp;
  final String id;

  Comment({
    required this.author,
    required this.text,
    required this.timestamp,
    required this.id,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    print('Parsing comment: $json');
    return Comment(
      author: json['author']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      id: json['_id']?.toString() ?? '',
    );
  }
}

class Task {
  final String id;
  final String task;
  final String client;
  final String tenant;
  final String project;
  final String priority;
  final String assigner;
  final String assignee;
  final String status;
  final bool archived;
  final String? archivedBy;
  final String? archivedDate;
  final String startDate;
  final String? endDate;
  final String notes;
  final List<String> dependencies;
  final String created;
  final String createdBy;
  final List<Comment> comments;
  final List<dynamic> subtasks;
  final List<dynamic> activity;
  final String updated;
  final String? updatedBy;

  Task({
    required this.id,
    required this.task,
    required this.client,
    required this.tenant,
    required this.project,
    required this.priority,
    required this.assigner,
    required this.assignee,
    required this.status,
    required this.archived,
    this.archivedBy,
    this.archivedDate,
    required this.startDate,
    this.endDate,
    required this.notes,
    required this.dependencies,
    required this.created,
    required this.createdBy,
    required this.comments,
    required this.subtasks,
    required this.activity,
    required this.updated,
    this.updatedBy,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    print('Parsing task JSON: $json');
    final commentsList = json['comments'] as List<dynamic>? ?? [];
    print('Raw comments list: $commentsList');
    final validComments = commentsList
        .asMap()
        .entries
        .where((entry) {
          final comment = entry.value;
          if (comment is Map<String, dynamic>) {
            final text = comment['text']?.toString();
            final isValid = text != null && text.isNotEmpty;
            if (!isValid) {
              print('Filtered out invalid comment at index ${entry.key}: $comment');
            }
            return isValid;
          } else {
            print('Filtered out non-map comment at index ${entry.key}: $comment');
            return false;
          }
        })
        .map((entry) => Comment.fromJson(entry.value as Map<String, dynamic>))
        .toList();
    print('Parsed comments: ${validComments.map((c) => c.text).toList()}');

    return Task(
      id: json['_id']?.toString() ?? '',
      task: json['task']?.toString() ?? '',
      client: json['client']?.toString() ?? '',
      tenant: json['tenant']?.toString() ?? '',
      project: json['project']?.toString() ?? '',
      priority: json['priority']?.toString() ?? '',
      assigner: json['assigner']?.toString() ?? '',
      assignee: json['assignee']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      archived: json['archived'] ?? false,
      archivedBy: json['archived_by']?.toString(),
      archivedDate: json['archived_date']?.toString(),
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString(),
      notes: json['notes']?.toString() ?? '',
      dependencies: List<String>.from(json['dependencies'] ?? []),
      created: json['created']?.toString() ?? '',
      createdBy: json['created_by']?.toString() ?? '',
      comments: validComments,
      subtasks: json['subtasks'] ?? [],
      activity: json['activity'] ?? [],
      updated: json['updated']?.toString() ?? '',
      updatedBy: json['updated_by']?.toString(),
    );
  }


}

class Assignee {
  final String id;
  final String username;
  final String? email;

  Assignee({required this.id, required this.username, this.email});

  factory Assignee.fromJson(Map<String, dynamic> json) {
    return Assignee(
      id: json['_id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'],
    );
  }
}