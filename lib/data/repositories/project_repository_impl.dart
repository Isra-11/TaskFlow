import 'dart:async';
import 'package:taskflow/data/datasources/local/project_local_ds.dart';
import 'package:taskflow/data/models/project_model.dart';
import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:uuid/uuid.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectLocalDataSource _localDs;
  final _uuid = const Uuid();
  final _controller = StreamController<List<Project>>.broadcast();

  ProjectRepositoryImpl(this._localDs);

  @override
  Future<List<Project>> getProjects({String? userId}) =>
      _localDs.getProjects(userId: userId);

  @override
  Future<Project?> getProjectById(String id) => _localDs.getProjectById(id);

  @override
  Future<Project> createProject(Project project) async {
    final model = ProjectModel.fromEntity(
      project.copyWith(
        id: _uuid.v4(),
        createdAt: DateTime.now(),
        memberIds: [project.ownerId],
      ),
    );
    final created = await _localDs.insertProject(model);
    _notifyStream();
    return created;
  }

  @override
  Future<Project> updateProject(Project project) async {
    final model = ProjectModel.fromEntity(project);
    final updated = await _localDs.updateProject(model);
    _notifyStream();
    return updated;
  }

  @override
  Future<void> deleteProject(String id) async {
    await _localDs.deleteProject(id);
    _notifyStream();
  }

  @override
  Future<Project> addMember(String projectId, String userId) async {
    final project = await _localDs.getProjectById(projectId);
    if (project == null) throw Exception('Projet introuvable');
    if (project.memberIds.contains(userId)) return project;
    final newMembers = [...project.memberIds, userId];
    return _localDs.updateMembers(projectId, newMembers);
  }

  @override
  Future<Project> removeMember(String projectId, String userId) async {
    final project = await _localDs.getProjectById(projectId);
    if (project == null) throw Exception('Projet introuvable');
    final newMembers = project.memberIds.where((id) => id != userId).toList();
    return _localDs.updateMembers(projectId, newMembers);
  }

  @override
  Stream<List<Project>> watchProjects({String? userId}) => _controller.stream;

  Future<void> _notifyStream() async {
    final projects = await getProjects();
    _controller.add(projects);
  }

  void dispose() => _controller.close();
}