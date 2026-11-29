import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class UpdateTaskUseCase {
  final TaskRepository _repository;
  UpdateTaskUseCase(this._repository);

  Future<void> call(TaskEntity task) {
    return _repository.updateTask(task);
  }
}
