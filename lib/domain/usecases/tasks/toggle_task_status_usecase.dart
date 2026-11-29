import '../../repositories/task_repository.dart';

class ToggleTaskStatusUseCase {
  final TaskRepository _repository;
  ToggleTaskStatusUseCase(this._repository);

  Future<void> call(String taskId, bool isCompleted) {
    return _repository.toggleTaskStatus(taskId, isCompleted);
  }
}
