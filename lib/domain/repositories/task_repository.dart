import 'package:taskflow/domain/entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks({String? projectId, String? assigneeId});
  Future<Task?> getTaskById(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<Task> assignTask(String taskId, String? assigneeId);
  Future<Task> updateTaskStatus(String taskId, TaskStatus status);
  Stream<List<Task>> watchTasks({String? projectId});
}