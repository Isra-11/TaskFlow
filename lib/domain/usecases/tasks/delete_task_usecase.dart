import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
 


class DeleteTaskUseCase {
  final TaskRepository _repository;
  DeleteTaskUseCase(this._repository);
 
  Future<void> call(String id) => _repository.deleteTask(id);
}