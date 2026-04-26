import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';



class UpdateProjectUseCase {
  final ProjectRepository _repository;
  UpdateProjectUseCase(this._repository);
 
  Future<Project> call(Project project) => _repository.updateProject(project);
}