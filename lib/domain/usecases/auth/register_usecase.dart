import '../../entities/user_entity.dart';
import '../../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;
  RegisterUseCase(this._repository);

  Future<UserEntity> call(String name, String email, String password) {
    return _repository.signUpWithEmailAndPassword(name, email, password);
  }
}
