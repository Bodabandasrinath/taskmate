import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/services/storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final StorageService? storageService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    this.storageService,
  });

  @override
  Stream<UserEntity?> get authStateChanges => remoteDataSource.authStateChanges;

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      if (user != null && storageService != null) {
        await storageService!.saveUserData(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(e.message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signInWithEmailAndPassword(
        email,
        password,
      );
      if (storageService != null) {
        await storageService!.saveUserData(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(e.message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> signUpWithEmailAndPassword(
    String name,
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signUpWithEmailAndPassword(
        name,
        email,
        password,
      );
      if (storageService != null) {
        await storageService!.saveUserData(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(e.message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
    } on AuthException catch (e) {
      throw AuthFailure(e.message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await remoteDataSource.signOut();
      if (storageService != null) {
        await storageService!.clearAuth();
      }
    } on AuthException catch (e) {
      throw AuthFailure(e.message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }
}
