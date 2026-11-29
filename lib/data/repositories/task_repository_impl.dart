import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;

  TaskRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<TaskEntity>> getTasksStream(String userId) {
    return remoteDataSource.getTasksStream(userId);
  }

  @override
  Future<List<TaskEntity>> getTasks(String userId) async {
    try {
      return await remoteDataSource.getTasks(userId);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<TaskEntity?> getTaskById(String taskId) async {
    try {
      return await remoteDataSource.getTaskById(taskId);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> createTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await remoteDataSource.createTask(model);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await remoteDataSource.updateTask(model);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await remoteDataSource.deleteTask(taskId);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> toggleTaskStatus(String taskId, bool isCompleted) async {
    try {
      await remoteDataSource.toggleTaskStatus(taskId, isCompleted);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, code: e.code);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
