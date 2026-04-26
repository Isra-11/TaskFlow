import 'package:taskflow/domain/entities/user.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;
  LoginUseCase(this._repository);

  Future<User> call({required String email, required String password}) {
    return _repository.login(email: email, password: password);
  }
}