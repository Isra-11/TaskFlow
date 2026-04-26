import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:taskflow/data/datasources/local/user_local_ds.dart';
import 'package:taskflow/data/models/user_model.dart';
import 'package:taskflow/domain/entities/user.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:uuid/uuid.dart';

class AuthRepositoryImpl implements AuthRepository {
  final UserLocalDataSource _localDs;
  final _uuid = const Uuid();

  AuthRepositoryImpl(this._localDs);

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final hash = _hashPassword(password);
    final user = await _localDs.getUserByEmailAndPassword(email, hash);
    if (user == null) throw Exception('Email ou mot de passe incorrect');
    await _localDs.saveSession(user.id);
    return user;
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final existing = await _localDs.getUserByEmail(email);
    if (existing != null) throw Exception('Cet email est déjà utilisé');

    final hash = _hashPassword(password);
    final user = UserModel(
      id: _uuid.v4(),
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );
    final data = user.toMap()..['password_hash'] = hash;
    final created = await _localDs.insertUser(data);
    await _localDs.saveSession(created.id);
    return created;
  }

  @override
  Future<void> logout() async {
    await _localDs.clearSession();
  }

  @override
  Future<User?> getCurrentUser() async {
    final userId = await _localDs.getSessionUserId();
    if (userId == null) return null;
    return _localDs.getUserById(userId);
  }

  @override
  Future<List<User>> getAllUsers() async {
    return _localDs.getAllUsers();
  }
}