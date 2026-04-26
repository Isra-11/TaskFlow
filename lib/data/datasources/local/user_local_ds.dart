import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/models/user_model.dart';

class UserLocalDataSource {
  final DatabaseHelper _db;
  UserLocalDataSource(this._db);

  Future<UserModel?> getUserByEmailAndPassword(
      String email, String passwordHash) async {
    final db = await _db.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, passwordHash],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await _db.database;
    final maps = await db.query('users',
        where: 'email = ?', whereArgs: [email], limit: 1);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await _db.database;
    final maps =
        await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await _db.database;
    final maps = await db.query('users', orderBy: 'name ASC');
    return maps.map(UserModel.fromMap).toList();
  }

  Future<UserModel> insertUser(Map<String, dynamic> data) async {
    final db = await _db.database;
    await db.insert('users', data);
    return UserModel.fromMap(data);
  }

  Future<void> saveSession(String userId) async {
    final db = await _db.database;
    await db.delete('sessions');
    await db.insert('sessions', {
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<String?> getSessionUserId() async {
    final db = await _db.database;
    final maps = await db.query('sessions',
        orderBy: 'created_at DESC', limit: 1);
    if (maps.isEmpty) return null;
    return maps.first['user_id'] as String?;
  }

  Future<void> clearSession() async {
    final db = await _db.database;
    await db.delete('sessions');
  }
}