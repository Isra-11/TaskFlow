
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
 

class CreateTaskUseCase {
  final TaskRepository _repository;
  CreateTaskUseCase(this._repository);
 
  Future<Task> call(Task task) => _repository.createTask(task);
}