import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/task_entity.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

// Stream of tasks for current user
final tasksStreamProvider = StreamProvider.autoDispose<List<TaskEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream.value([]);
  }
  final getTasksUseCase = ref.watch(getTasksUseCaseProvider);
  return getTasksUseCase.callStream(user.id);
});

class TaskActionState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  const TaskActionState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  TaskActionState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return TaskActionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class TaskActionNotifier extends Notifier<TaskActionState> {
  final _uuid = const Uuid();

  @override
  TaskActionState build() {
    return const TaskActionState();
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final user = ref.read(currentUserProvider);
      final userId = user?.id ?? 'gig-worker-demo-id';

      final newTask = TaskEntity(
        id: _uuid.v4(),
        userId: userId,
        title: title.trim(),
        description: description.trim(),
        dueDate: dueDate,
        priority: priority,
        isCompleted: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createTaskUseCase = ref.read(createTaskUseCaseProvider);
      await createTaskUseCase(newTask);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Task created successfully!',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to create task.');
      return false;
    }
  }

  Future<bool> updateTask({
    required String id,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
    required bool isCompleted,
    required DateTime createdAt,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final user = ref.read(currentUserProvider);
      final userId = user?.id ?? 'gig-worker-demo-id';

      final updatedTask = TaskEntity(
        id: id,
        userId: userId,
        title: title.trim(),
        description: description.trim(),
        dueDate: dueDate,
        priority: priority,
        isCompleted: isCompleted,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

      final updateTaskUseCase = ref.read(updateTaskUseCaseProvider);
      await updateTaskUseCase(updatedTask);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Task updated successfully!',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to update task.');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final deleteTaskUseCase = ref.read(deleteTaskUseCaseProvider);
      await deleteTaskUseCase(taskId);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Task deleted successfully.',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to delete task.');
      return false;
    }
  }

  Future<bool> toggleTaskStatus(String taskId, bool isCompleted) async {
    try {
      final toggleUseCase = ref.read(toggleTaskStatusUseCaseProvider);
      await toggleUseCase(taskId, isCompleted);
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final taskActionNotifierProvider =
    NotifierProvider<TaskActionNotifier, TaskActionState>(TaskActionNotifier.new);
