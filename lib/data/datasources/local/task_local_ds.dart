import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/models/task_model.dart';

class TaskLocalDataSource {
  final DatabaseHelper _db;
  TaskLocalDataSource(this._db);

  Future<List<TaskModel>> getTasks({
    String? projectId,
    String? assigneeId,
  }) async {
    final db = await _db.database;
    String? where;
    List<dynamic>? whereArgs;

    if (projectId != null && assigneeId != null) {
      where = 'project_id = ? AND assignee_id = ?';
      whereArgs = [projectId, assigneeId];
    } else if (projectId != null) {
      where = 'project_id = ?';
      whereArgs = [projectId];
    } else if (assigneeId != null) {
      where = 'assignee_id = ?';
      whereArgs = [assigneeId];
    }

    final maps = await db.query(
      'tasks',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );
    return maps.map(TaskModel.fromMap).toList();
  }

  Future<TaskModel?> getTaskById(String id) async {
    final db = await _db.database;
    final maps =
        await db.query('tasks', where: 'id = ?', whereArgs: [id], limit: 1);
    if (maps.isEmpty) return null;
    return TaskModel.fromMap(maps.first);
  }

  Future<TaskModel> insertTask(TaskModel task) async {
    final db = await _db.database;
    await db.insert('tasks', task.toMap());
    return task;
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    final db = await _db.database;
    final updated = TaskModel.fromEntity(
      task.copyWith(updatedAt: DateTime.now()),
    );
    await db.update(
      'tasks',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    return updated;
  }

  Future<void> deleteTask(String id) async {
    final db = await _db.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getTaskStats(String? userId) async {
    final db = await _db.database;
    String? where = userId != null ? 'creator_id = ?' : null;
    List<dynamic>? args = userId != null ? [userId] : null;

    final all = await db.query('tasks', where: where, whereArgs: args);
    int todo = 0, inProgress = 0, done = 0;
    for (final t in all) {
      switch (t['status']) {
        case 'todo':
          todo++;
          break;
        case 'in_progress':
          inProgress++;
          break;
        case 'done':
          done++;
          break;
      }
    }
    return {'total': all.length, 'todo': todo, 'inProgress': inProgress, 'done': done};
  }
}