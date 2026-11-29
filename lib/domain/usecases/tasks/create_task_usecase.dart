import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class CreateTaskUseCase {
  final TaskRepository _repository;
  CreateTaskUseCase(this._repository);

  Future<void> call(TaskEntity task) {
    return _repository.createTask(task);
  }
}
