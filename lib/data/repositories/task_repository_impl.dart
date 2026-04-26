import 'dart:async';
import 'package:taskflow/data/datasources/local/task_local_ds.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:uuid/uuid.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _localDs;
  final _uuid = const Uuid();
  final _controller = StreamController<List<Task>>.broadcast();

  TaskRepositoryImpl(this._localDs);

  @override
  Future<List<Task>> getTasks({String? projectId, String? assigneeId}) async {
    return _localDs.getTasks(projectId: projectId, assigneeId: assigneeId);
  }

  @override
  Future<Task?> getTaskById(String id) => _localDs.getTaskById(id);

  @override
  Future<Task> createTask(Task task) async {
    final model = TaskModel.fromEntity(
      task.copyWith(
        id: _uuid.v4(),
        createdAt: DateTime.now(),
        status: TaskStatus.todo,
      ),
    );
    final created = await _localDs.insertTask(model);
    _notifyStream(projectId: created.projectId);
    return created;
  }

  @override
  Future<Task> updateTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    final updated = await _localDs.updateTask(model);
    _notifyStream(projectId: updated.projectId);
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    final task = await _localDs.getTaskById(id);
    await _localDs.deleteTask(id);
    _notifyStream(projectId: task?.projectId);
  }

  @override
  Future<Task> assignTask(String taskId, String? assigneeId) async {
    final task = await _localDs.getTaskById(taskId);
    if (task == null) throw Exception('Tâche introuvable');
    return updateTask(task.copyWith(assigneeId: assigneeId));
  }

  @override
  Future<Task> updateTaskStatus(String taskId, TaskStatus status) async {
    final task = await _localDs.getTaskById(taskId);
    if (task == null) throw Exception('Tâche introuvable');
    return updateTask(task.copyWith(status: status));
  }

  @override
  Stream<List<Task>> watchTasks({String? projectId}) => _controller.stream;

  Future<void> _notifyStream({String? projectId}) async {
    final tasks = await getTasks(projectId: projectId);
    _controller.add(tasks);
  }

  void dispose() => _controller.close();
}