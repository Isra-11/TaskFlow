import 'dart:convert';
import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/models/project_model.dart';

class ProjectLocalDataSource {
  final DatabaseHelper _db;
  ProjectLocalDataSource(this._db);

  Future<List<ProjectModel>> getProjects({String? userId}) async {
    final db = await _db.database;
    final maps = await db.query('projects', orderBy: 'created_at DESC');
    final projects = maps.map(ProjectModel.fromMap).toList();

    if (userId == null) return projects;

    // Filter where user is owner or member
    return projects
        .where((p) => p.ownerId == userId || p.memberIds.contains(userId))
        .toList();
  }

  Future<ProjectModel?> getProjectById(String id) async {
    final db = await _db.database;
    final maps = await db.query(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ProjectModel.fromMap(maps.first);
  }

  Future<ProjectModel> insertProject(ProjectModel project) async {
    final db = await _db.database;
    await db.insert('projects', project.toMap());
    return project;
  }

  Future<ProjectModel> updateProject(ProjectModel project) async {
    final db = await _db.database;
    final updated = ProjectModel.fromEntity(
      project.copyWith(updatedAt: DateTime.now()),
    );
    await db.update(
      'projects',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
    return updated;
  }

  Future<void> deleteProject(String id) async {
    final db = await _db.database;
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<ProjectModel> updateMembers(
      String projectId, List<String> memberIds) async {
    final db = await _db.database;
    await db.update(
      'projects',
      {
        'member_ids': jsonEncode(memberIds),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [projectId],
    );
    final project = await getProjectById(projectId);
    return project!;
  }
}