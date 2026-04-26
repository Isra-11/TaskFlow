import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
 



class AssignTaskUseCase {
  final TaskRepository _repository;
  AssignTaskUseCase(this._repository);
 
  Future<Task> call(String taskId, String? assigneeId) =>
      _repository.assignTask(taskId, assigneeId);
}