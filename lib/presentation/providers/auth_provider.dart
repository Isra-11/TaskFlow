import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/datasources/local/user_local_ds.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';
import 'package:taskflow/domain/entities/user.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/usecases/auth/login_usecase.dart';
import 'package:taskflow/domain/usecases/auth/logout_usecase.dart';
import 'package:taskflow/domain/usecases/auth/register_usecase.dart';

// ─ Dependency providers 

final userLocalDsProvider = Provider<UserLocalDataSource>((ref) {
  return UserLocalDataSource(DatabaseHelper.instance);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(userLocalDsProvider));
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

// ─ Auth state

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final repo = _ref.read(authRepositoryProvider);
      final user = await repo.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final useCase = _ref.read(loginUseCaseProvider);
      final user = await useCase(email: email, password: password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final useCase = _ref.read(registerUseCaseProvider);
      final user = await useCase(name: name, email: email, password: password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> logout() async {
    final useCase = _ref.read(logoutUseCaseProvider);
    await useCase();
    state = const AsyncValue.data(null);
  }
}

// ─ All users (for assignment) 

final allUsersProvider = FutureProvider<List<User>>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getAllUsers();
});