import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Stream<List<TaskModel>> getTasksStream(String userId);
  Future<List<TaskModel>> getTasks(String userId);
  Future<TaskModel?> getTaskById(String taskId);
  Future<void> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId);
  Future<void> toggleTaskStatus(String taskId, bool isCompleted);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final FirebaseFirestore? firestore;

  // In-memory fallback store if Firestore is in offline/demo mode
  final List<TaskModel> _mockTasks = [];
  final _mockTasksStreamController = StreamController<List<TaskModel>>.broadcast();

  TaskRemoteDataSourceImpl({this.firestore}) {
    _initDefaultMockTasks();
  }

  void _initDefaultMockTasks() {
    final now = DateTime.now();
    _mockTasks.addAll([
      TaskModel(
        id: 'task-mock-1',
        userId: 'gig-worker-demo-id',
        title: 'Deliver Upwork UI Assets to Client',
        description: 'Export Figma screens into PNG/SVG and deliver final responsive design components.',
        dueDate: now.add(const Duration(hours: 4)),
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      TaskModel(
        id: 'task-mock-2',
        userId: 'gig-worker-demo-id',
        title: 'Prepare Weekly Freelance Timesheet',
        description: 'Log billable hours for mobile app development milestones and submit invoice.',
        dueDate: now.add(const Duration(hours: 8)),
        priority: TaskPriority.medium,
        isCompleted: true,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      TaskModel(
        id: 'task-mock-3',
        userId: 'gig-worker-demo-id',
        title: 'Review Client Contract for Q1 Project',
        description: 'Verify scope of work, payment schedules, and NDA requirements for next contract.',
        dueDate: now.add(const Duration(days: 2)),
        priority: TaskPriority.low,
        isCompleted: false,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      TaskModel(
        id: 'task-mock-4',
        userId: 'gig-worker-demo-id',
        title: 'Complete Flutter Clean Architecture Refactor',
        description: 'Refactor presentation and data repositories for TaskMate assignment deliverable.',
        dueDate: now.add(const Duration(hours: 1)),
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
    ]);
  }

  bool get _isFirestoreAvailable {
    try {
      if (firestore == null || firestore!.app.name.isEmpty) {
        return false;
      }
      final apiKey = firestore!.app.options.apiKey;
      final projectId = firestore!.app.options.projectId;
      if (apiKey.isEmpty ||
          apiKey.contains('Demo') ||
          apiKey.contains('abcdef') ||
          projectId.contains('whatbytes') ||
          projectId.isEmpty) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<List<TaskModel>> getTasksStream(String userId) async* {
    if (_isFirestoreAvailable) {
      yield* firestore!
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
        final tasks = snapshot.docs
            .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
            .toList();
        tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return tasks;
      });
    } else {
      final initial = _mockTasks.where((t) => t.userId == userId || userId.isEmpty || userId == 'gig-worker-demo-id').toList();
      initial.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      yield initial;

      yield* _mockTasksStreamController.stream.map((list) {
        final filtered = list.where((t) => t.userId == userId || userId.isEmpty || userId == 'gig-worker-demo-id').toList();
        filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return filtered;
      });
    }
  }

  void _emitMockTasks(String userId) {
    _mockTasksStreamController.add(List.from(_mockTasks));
  }

  @override
  Future<List<TaskModel>> getTasks(String userId) async {
    if (_isFirestoreAvailable) {
      try {
        final snapshot = await firestore!
            .collection('tasks')
            .where('userId', isEqualTo: userId)
            .get();

        final tasks = snapshot.docs
            .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
            .toList();
        tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return tasks;
      } catch (e) {
        throw ServerException('Failed to load tasks: ${e.toString()}');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 300));
      final filtered = _mockTasks.where((t) => t.userId == userId || userId.isEmpty || userId == 'gig-worker-demo-id').toList();
      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return filtered;
    }
  }

  @override
  Future<TaskModel?> getTaskById(String taskId) async {
    if (_isFirestoreAvailable) {
      try {
        final doc = await firestore!.collection('tasks').doc(taskId).get();
        if (doc.exists && doc.data() != null) {
          return TaskModel.fromMap(doc.data()!, doc.id);
        }
        return null;
      } catch (e) {
        throw ServerException('Failed to fetch task: ${e.toString()}');
      }
    } else {
      try {
        return _mockTasks.firstWhere((t) => t.id == taskId);
      } catch (_) {
        return null;
      }
    }
  }

  @override
  Future<void> createTask(TaskModel task) async {
    if (_isFirestoreAvailable) {
      try {
        await firestore!.collection('tasks').doc(task.id).set(task.toMap());
      } catch (e) {
        throw ServerException('Failed to create task: ${e.toString()}');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 300));
      _mockTasks.insert(0, task);
      _emitMockTasks(task.userId);
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    if (_isFirestoreAvailable) {
      try {
        await firestore!.collection('tasks').doc(task.id).update(task.toMap());
      } catch (e) {
        throw ServerException('Failed to update task: ${e.toString()}');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 300));
      final index = _mockTasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _mockTasks[index] = task;
        _emitMockTasks(task.userId);
      }
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    if (_isFirestoreAvailable) {
      try {
        await firestore!.collection('tasks').doc(taskId).delete();
      } catch (e) {
        throw ServerException('Failed to delete task: ${e.toString()}');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 300));
      _mockTasks.removeWhere((t) => t.id == taskId);
      _mockTasksStreamController.add(List.from(_mockTasks));
    }
  }

  @override
  Future<void> toggleTaskStatus(String taskId, bool isCompleted) async {
    if (_isFirestoreAvailable) {
      try {
        await firestore!.collection('tasks').doc(taskId).update({
          'isCompleted': isCompleted,
          'updatedAt': Timestamp.now(),
        });
      } catch (e) {
        throw ServerException('Failed to toggle status: ${e.toString()}');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 200));
      final index = _mockTasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final existing = _mockTasks[index];
        _mockTasks[index] = existing.copyWith(
          isCompleted: isCompleted,
          updatedAt: DateTime.now(),
        ) as TaskModel;
        _emitMockTasks(existing.userId);
      }
    }
  }
}
