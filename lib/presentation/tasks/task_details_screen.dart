import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import '../../routes/app_routes.dart';
import '../providers/task_provider.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_chip.dart';

class TaskDetailsScreen extends ConsumerStatefulWidget {
  final TaskEntity task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  ConsumerState<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends ConsumerState<TaskDetailsScreen> {
  late TaskEntity _currentTask;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    // Keep local task in sync if stream updates
    final tasksAsync = ref.watch(tasksStreamProvider);
    tasksAsync.whenData((tasks) {
      final updated = tasks.where((t) => t.id == _currentTask.id).toList();
      if (updated.isNotEmpty && mounted) {
        setState(() {
          _currentTask = updated.first;
        });
      }
    });

    final taskActionNotifier = ref.read(taskActionNotifierProvider.notifier);
    final isOverdue = !_currentTask.isCompleted && DateFormatter.isOverdue(_currentTask.dueDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Task',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.editTask,
                arguments: _currentTask,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            tooltip: 'Delete Task',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              final confirm = await ConfirmationDialog.show(
                context: context,
                title: 'Delete Task',
                message: 'Are you sure you want to delete this task? This action cannot be reversed.',
                confirmText: 'Delete',
                isDestructive: true,
              );

              if (confirm == true) {
                await taskActionNotifier.deleteTask(_currentTask.id);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Task deleted successfully.'),
                    backgroundColor: AppColors.textPrimary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                navigator.pop();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Priority & Status Chips Row
              Row(
                children: [
                  PriorityBadge(priority: _currentTask.priority),
                  const SizedBox(width: 10),
                  StatusChip(isCompleted: _currentTask.isCompleted),
                  const Spacer(),
                  if (isOverdue)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.priorityHighBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_rounded, size: 14, color: AppColors.priorityHigh),
                          SizedBox(width: 4),
                          Text(
                            'OVERDUE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.priorityHigh,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                _currentTask.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 20),

              // Due Date Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isOverdue ? AppColors.priorityHighBg : AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.event_rounded,
                        color: isOverdue ? AppColors.priorityHigh : AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Deadline / Due Date',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.formatDateTime(_currentTask.dueDate),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isOverdue ? AppColors.priorityHigh : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.formatRelative(_currentTask.dueDate),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isOverdue ? AppColors.priorityHigh : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Description Section
              const Text(
                'Description & Scope',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _currentTask.description.isNotEmpty
                      ? _currentTask.description
                      : 'No description provided.',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Meta Information (Created and Updated)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Created On:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        Text(
                          DateFormatter.formatDateTime(_currentTask.createdAt),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Last Updated:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        Text(
                          DateFormatter.formatDateTime(_currentTask.updatedAt),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // Mark Status Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: Icon(
                    _currentTask.isCompleted
                        ? Icons.remove_done_rounded
                        : Icons.check_circle_rounded,
                    size: 20,
                  ),
                  label: Text(
                    _currentTask.isCompleted
                        ? 'Mark as Incomplete'
                        : 'Mark as Completed',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentTask.isCompleted
                        ? AppColors.textSecondary
                        : AppColors.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final newStatus = !_currentTask.isCompleted;
                    await taskActionNotifier.toggleTaskStatus(_currentTask.id, newStatus);
                    if (!mounted) return;
                    setState(() {
                      _currentTask = _currentTask.copyWith(
                        isCompleted: newStatus,
                        updatedAt: DateTime.now(),
                      );
                    });
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          newStatus
                              ? 'Task completed! Great work! 🎉'
                              : 'Task marked as pending.',
                        ),
                        backgroundColor: newStatus ? AppColors.success : AppColors.warning,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
