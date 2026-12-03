import 'package:flutter/foundation.dart';

@immutable
class TaskModel {
  final int? id;
  final String title;
  final String description;
  final DateTime deadline;
  final String category;
  final int priority;
  final bool isReminderActive;
  final int isCompleted;

  const TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.category,
    required this.priority,
    required this.isReminderActive,
    this.isCompleted = 0,
  });

  bool get isDone => isCompleted == 1;

  bool isOverdueAt(DateTime now) => !isDone && deadline.isBefore(now);

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      category: map['category'] as String,
      priority: map['priority'] as int,
      isReminderActive: map['is_reminder_active'] == 1,
      isCompleted: (map['is_completed'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'category': category,
      'priority': priority,
      'is_reminder_active': isReminderActive ? 1 : 0,
      'is_completed': isCompleted,
    };
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? deadline,
    String? category,
    int? priority,
    bool? isReminderActive,
    int? isCompleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isReminderActive: isReminderActive ?? this.isReminderActive,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskModel &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.deadline == deadline &&
        other.category == category &&
        other.priority == priority &&
        other.isReminderActive == isReminderActive &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    deadline,
    category,
    priority,
    isReminderActive,
    isCompleted,
  );
}
