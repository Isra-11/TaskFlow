import 'package:taskflow/data/datasources/remote/api_client.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/domain/entities/task.dart';

class TaskRemoteDataSource {
  final ApiClient _client;

  TaskRemoteDataSource(this._client);

  // ── Endpoints ─────────────────────────────────────────────────────────────

  static const String _tasksPath = '/tasks';

  // ── GET all tasks ─────────────────────────────────────────────────────────

  Future<List<TaskModel>> getTasks({
    String? projectId,
    String? assigneeId,
    String? status,
  }) async {
    final response = await _client.get(
      _tasksPath,
      queryParameters: {
        if (projectId != null) 'project_id': projectId,
        if (assigneeId != null) 'assignee_id': assigneeId,
        if (status != null) 'status': status,
      },
    );

    final List<dynamic> data = response.data['data'] ?? response.data;
    return data.map((json) => TaskModel.fromMap(_sanitize(json))).toList();
  }

  // ── GET task by id ────────────────────────────────────────────────────────

  Future<TaskModel?> getTaskById(String id) async {
    final response = await _client.get('$_tasksPath/$id');
    if (response.data == null) return null;
    final json = response.data['data'] ?? response.data;
    return TaskModel.fromMap(_sanitize(json));
  }

  // ── POST create task ──────────────────────────────────────────────────────

  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _client.post(
      _tasksPath,
      data: task.toMap(),
    );
    final json = response.data['data'] ?? response.data;
    return TaskModel.fromMap(_sanitize(json));
  }

  // ── PUT update task ───────────────────────────────────────────────────────

  Future<TaskModel> updateTask(TaskModel task) async {
    final response = await _client.put(
      '$_tasksPath/${task.id}',
      data: task.toMap(),
    );
    final json = response.data['data'] ?? response.data;
    return TaskModel.fromMap(_sanitize(json));
  }

  // ── PATCH update status ───────────────────────────────────────────────────

  Future<TaskModel> updateTaskStatus(String id, TaskStatus status) async {
    final response = await _client.patch(
      '$_tasksPath/$id/status',
      data: {'status': status.value},
    );
    final json = response.data['data'] ?? response.data;
    return TaskModel.fromMap(_sanitize(json));
  }

  // ── PATCH assign task ─────────────────────────────────────────────────────

  Future<TaskModel> assignTask(String id, String? assigneeId) async {
    final response = await _client.patch(
      '$_tasksPath/$id/assign',
      data: {'assignee_id': assigneeId},
    );
    final json = response.data['data'] ?? response.data;
    return TaskModel.fromMap(_sanitize(json));
  }

  // ── DELETE task ───────────────────────────────────────────────────────────

  Future<void> deleteTask(String id) async {
    await _client.delete('$_tasksPath/$id');
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Normalise les clés renvoyées par l'API vers le format
  /// attendu par [TaskModel.fromMap] (snake_case local).
  Map<String, dynamic> _sanitize(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'title': json['title'],
      'description': json['description'],
      'status': json['status'] ?? 'todo',
      'priority': json['priority'] ?? 'medium',
      'due_date': json['due_date'] ?? json['dueDate'],
      'project_id': json['project_id'] ?? json['projectId'],
      'creator_id': json['creator_id'] ?? json['creatorId'],
      'assignee_id': json['assignee_id'] ?? json['assigneeId'],
      'created_at': json['created_at'] ?? json['createdAt'],
      'updated_at': json['updated_at'] ?? json['updatedAt'],
    };
  }
}