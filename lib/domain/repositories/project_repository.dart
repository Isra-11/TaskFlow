import 'package:taskflow/domain/entities/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getProjects({String? userId});
  Future<Project?> getProjectById(String id);
  Future<Project> createProject(Project project);
  Future<Project> updateProject(Project project);
  Future<void> deleteProject(String id);
  Future<Project> addMember(String projectId, String userId);
  Future<Project> removeMember(String projectId, String userId);
  Stream<List<Project>> watchProjects({String? userId});
}