import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository _repository;
  GetTasksUseCase(this._repository);

  Stream<List<TaskEntity>> callStream(String userId) {
    return _repository.getTasksStream(userId);
  }

  Future<List<TaskEntity>> call(String userId) {
    return _repository.getTasks(userId);
  }
}
