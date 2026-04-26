import 'package:taskflow/domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.status = TaskStatus.todo,
    super.priority = TaskPriority.medium,
    super.dueDate,
    super.projectId,
    required super.creatorId,
    super.assigneeId,
    required super.createdAt,
    super.updatedAt,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      status: TaskStatusExtension.fromString(map['status'] as String),
      priority: TaskPriorityExtension.fromString(map['priority'] as String),
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'] as String)
          : null,
      projectId: map['project_id'] as String?,
      creatorId: map['creator_id'] as String,
      assigneeId: map['assignee_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.value,
      'priority': priority.value,
      'due_date': dueDate?.toIso8601String(),
      'project_id': projectId,
      'creator_id': creatorId,
      'assignee_id': assigneeId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      dueDate: task.dueDate,
      projectId: task.projectId,
      creatorId: task.creatorId,
      assigneeId: task.assigneeId,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }
}