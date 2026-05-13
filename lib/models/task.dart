// lib/models/task.dart

class Task {
  final int? id;
  final int userId;

  final String title;
  final String description;
  final String dueDate;
  final String? completedDate;
  final String category;

  final int isCompleted;

  const Task({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.dueDate,
    this.completedDate,
    required this.category,
    this.isCompleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'completed_date': completedDate,
      'category': category,
      'is_completed': isCompleted,
    };
  }

  factory Task.fromMap(
    Map<String, dynamic> map,
  ) {
    return Task(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      dueDate: map['due_date'] as String,
      completedDate: map['completed_date'] as String?,
      category: map['category'] as String,
      isCompleted: map['is_completed'] as int,
    );
  }
}
