import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
 
class GetTasksUseCase {
  final TaskRepository _repository;
  GetTasksUseCase(this._repository);
 
  Future<List<Task>> call({String? projectId, String? assigneeId}) {
    return _repository.getTasks(projectId: projectId, assigneeId: assigneeId);
  }
}
 
class GetTaskByIdUseCase {
  final TaskRepository _repository;
  GetTaskByIdUseCase(this._repository);
 
  Future<Task?> call(String id) => _repository.getTaskById(id);
}