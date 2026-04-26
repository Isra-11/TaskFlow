import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';




class DeleteProjectUseCase {
  final ProjectRepository _repository;
  DeleteProjectUseCase(this._repository);
 
  Future<void> call(String id) => _repository.deleteProject(id);
}