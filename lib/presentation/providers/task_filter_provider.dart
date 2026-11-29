import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import 'task_provider.dart';

enum TaskSortOption {
  dueDateAsc('Due Date: Earliest First'),
  dueDateDesc('Due Date: Latest First'),
  priorityDesc('Priority: High to Low'),
  priorityAsc('Priority: Low to High'),
  titleAsc('Title: A to Z');

  final String label;
  const TaskSortOption(this.label);
}

class TaskFilterState {
  final TaskPriority? priority; // null = all
  final bool? isCompleted; // null = all, true = completed, false = incomplete
  final String dateFilter; // 'all', 'today', 'upcoming', 'overdue'
  final TaskSortOption sortOption;
  final String searchQuery;

  const TaskFilterState({
    this.priority,
    this.isCompleted,
    this.dateFilter = 'all',
    this.sortOption = TaskSortOption.dueDateAsc,
    this.searchQuery = '',
  });

  TaskFilterState copyWith({
    TaskPriority? priority,
    bool clearPriority = false,
    bool? isCompleted,
    bool clearStatus = false,
    String? dateFilter,
    TaskSortOption? sortOption,
    String? searchQuery,
  }) {
    return TaskFilterState(
      priority: clearPriority ? null : (priority ?? this.priority),
      isCompleted: clearStatus ? null : (isCompleted ?? this.isCompleted),
      dateFilter: dateFilter ?? this.dateFilter,
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  bool get hasActiveFilters =>
      priority != null ||
      isCompleted != null ||
      dateFilter != 'all' ||
      searchQuery.isNotEmpty;
}

class TaskFilterNotifier extends Notifier<TaskFilterState> {
  @override
  TaskFilterState build() {
    return const TaskFilterState();
  }

  void setPriority(TaskPriority? priority) {
    if (state.priority == priority) {
      state = state.copyWith(clearPriority: true);
    } else {
      state = state.copyWith(priority: priority);
    }
  }

  void setStatus(bool? isCompleted) {
    if (state.isCompleted == isCompleted) {
      state = state.copyWith(clearStatus: true);
    } else {
      state = state.copyWith(isCompleted: isCompleted);
    }
  }

  void setDateFilter(String filter) {
    state = state.copyWith(dateFilter: filter);
  }

  void setSortOption(TaskSortOption sortOption) {
    state = state.copyWith(sortOption: sortOption);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void resetFilters() {
    state = const TaskFilterState();
  }
}

final taskFilterNotifierProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilterState>(TaskFilterNotifier.new);

// Filtered and Sorted Tasks Provider
final filteredTasksProvider = Provider.autoDispose<AsyncValue<List<TaskEntity>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  final filterState = ref.watch(taskFilterNotifierProvider);

  return tasksAsync.whenData((tasks) {
    var result = List<TaskEntity>.from(tasks);

    // 1. Search filter
    if (filterState.searchQuery.trim().isNotEmpty) {
      final query = filterState.searchQuery.trim().toLowerCase();
      result = result.where((task) {
        return task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
      }).toList();
    }

    // 2. Priority filter
    if (filterState.priority != null) {
      result = result.where((task) => task.priority == filterState.priority).toList();
    }

    // 3. Status filter
    if (filterState.isCompleted != null) {
      result = result.where((task) => task.isCompleted == filterState.isCompleted).toList();
    }

    // 4. Date filter
    if (filterState.dateFilter == 'today') {
      result = result.where((task) => DateFormatter.isToday(task.dueDate)).toList();
    } else if (filterState.dateFilter == 'upcoming') {
      result = result.where((task) => DateFormatter.isUpcoming(task.dueDate)).toList();
    } else if (filterState.dateFilter == 'overdue') {
      result = result.where((task) => !task.isCompleted && DateFormatter.isOverdue(task.dueDate)).toList();
    }

    // 5. Sorting
    switch (filterState.sortOption) {
      case TaskSortOption.dueDateAsc:
        result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        break;
      case TaskSortOption.dueDateDesc:
        result.sort((a, b) => b.dueDate.compareTo(a.dueDate));
        break;
      case TaskSortOption.priorityDesc:
        result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case TaskSortOption.priorityAsc:
        result.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
      case TaskSortOption.titleAsc:
        result.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }

    return result;
  });
});

// Dashboard Metrics Model
class TaskSummaryMetrics {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final double completionRate;
  final List<TaskEntity> todayTasks;
  final List<TaskEntity> upcomingTasks;

  const TaskSummaryMetrics({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.completionRate,
    required this.todayTasks,
    required this.upcomingTasks,
  });
}

// Summary Metrics Provider
final taskSummaryMetricsProvider = Provider.autoDispose<AsyncValue<TaskSummaryMetrics>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);

  return tasksAsync.whenData((tasks) {
    final total = tasks.length;
    final completed = tasks.where((t) => t.isCompleted).length;
    final pending = total - completed;
    final rate = total == 0 ? 0.0 : (completed / total);

    final todayTasks = tasks.where((t) => DateFormatter.isToday(t.dueDate)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final upcomingTasks = tasks.where((t) => DateFormatter.isUpcoming(t.dueDate)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return TaskSummaryMetrics(
      totalTasks: total,
      completedTasks: completed,
      pendingTasks: pending,
      completionRate: rate,
      todayTasks: todayTasks,
      upcomingTasks: upcomingTasks,
    );
  });
});
