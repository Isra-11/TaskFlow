
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
 
class UpdateTaskUseCase {
  final TaskRepository _repository;
  UpdateTaskUseCase(this._repository);
 
  Future<Task> call(Task task) => _repository.updateTask(task);
}

class UpdateTaskStatusUseCase {
  final TaskRepository _repository;
  UpdateTaskStatusUseCase(this._repository);
 
  Future<Task> call(String taskId, TaskStatus status) =>
      _repository.updateTaskStatus(taskId, status);
}