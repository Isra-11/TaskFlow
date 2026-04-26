import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';


class CreateProjectUseCase {
  final ProjectRepository _repository;
  CreateProjectUseCase(this._repository);
 
  Future<Project> call(Project project) => _repository.createProject(project);
}

class AddMemberUseCase {
  final ProjectRepository _repository;
  AddMemberUseCase(this._repository);
 
  Future<Project> call(String projectId, String userId) =>
      _repository.addMember(projectId, userId);
}
 