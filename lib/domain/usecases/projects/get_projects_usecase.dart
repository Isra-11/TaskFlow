import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
 
class GetProjectsUseCase {
  final ProjectRepository _repository;
  GetProjectsUseCase(this._repository);
 
  Future<List<Project>> call({String? userId}) =>
      _repository.getProjects(userId: userId);
}
 
class GetProjectByIdUseCase {
  final ProjectRepository _repository;
  GetProjectByIdUseCase(this._repository);
 
  Future<Project?> call(String id) => _repository.getProjectById(id);
}