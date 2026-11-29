import '../entities/task_entity.dart';

abstract class TaskRepository {
  Stream<List<TaskEntity>> getTasksStream(String userId);
  Future<List<TaskEntity>> getTasks(String userId);
  Future<TaskEntity?> getTaskById(String taskId);
  Future<void> createTask(TaskEntity task);
  Future<void> updateTask(TaskEntity task);
  Future<void> deleteTask(String taskId);
  Future<void> toggleTaskStatus(String taskId, bool isCompleted);
}
