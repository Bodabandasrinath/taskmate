import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../../routes/app_routes.dart';
import '../providers/task_filter_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/task_card.dart';

class AllTasksScreen extends ConsumerStatefulWidget {
  const AllTasksScreen({super.key});

  @override
  ConsumerState<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends ConsumerState<AllTasksScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final filterState = ref.read(taskFilterNotifierProvider);
    _searchController.text = filterState.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasksAsync = ref.watch(filteredTasksProvider);
    final filterState = ref.watch(taskFilterNotifierProvider);
    final filterNotifier = ref.read(taskFilterNotifierProvider.notifier);
    final taskActionNotifier = ref.read(taskActionNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Tasks'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: filterState.hasActiveFilters,
              child: const Icon(Icons.filter_list_rounded),
            ),
            tooltip: 'Filter & Sort',
            onPressed: () => FilterBottomSheet.show(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Quick Filter Pills
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: AppColors.surface,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => filterNotifier.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search tasks by title or keyword...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              filterNotifier.setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildQuickFilterChip(
                        label: 'All',
                        isSelected: filterState.priority == null &&
                            filterState.isCompleted == null &&
                            filterState.dateFilter == 'all',
                        onTap: () => filterNotifier.resetFilters(),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'High Priority',
                        isSelected: filterState.priority == TaskPriority.high,
                        onTap: () => filterNotifier.setPriority(TaskPriority.high),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'Medium Priority',
                        isSelected: filterState.priority == TaskPriority.medium,
                        onTap: () => filterNotifier.setPriority(TaskPriority.medium),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'Low Priority',
                        isSelected: filterState.priority == TaskPriority.low,
                        onTap: () => filterNotifier.setPriority(TaskPriority.low),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'Pending',
                        isSelected: filterState.isCompleted == false,
                        onTap: () => filterNotifier.setStatus(false),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'Completed',
                        isSelected: filterState.isCompleted == true,
                        onTap: () => filterNotifier.setStatus(true),
                      ),
                      const SizedBox(width: 8),
                      _buildQuickFilterChip(
                        label: 'Today',
                        isSelected: filterState.dateFilter == 'today',
                        onTap: () => filterNotifier.setDateFilter(
                          filterState.dateFilter == 'today' ? 'all' : 'today',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Task List Body
          Expanded(
            child: filteredTasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return EmptyStateWidget(
                    title: filterState.hasActiveFilters
                        ? 'No Tasks Match Filters'
                        : 'No Tasks Found',
                    message: filterState.hasActiveFilters
                        ? 'Try clearing or modifying your search and filter criteria.'
                        : 'Create your first gig task to start organizing your deliverables.',
                    buttonText: filterState.hasActiveFilters
                        ? 'Reset Filters'
                        : 'Create New Task',
                    onButtonPressed: () {
                      if (filterState.hasActiveFilters) {
                        _searchController.clear();
                        filterNotifier.resetFilters();
                      } else {
                        Navigator.pushNamed(context, AppRoutes.addTask);
                      }
                    },
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(tasksStreamProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    itemCount: tasks.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskCard(
                        task: task,
                        onStatusChanged: (val) {
                          taskActionNotifier.toggleTaskStatus(task.id, val);
                        },
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.taskDetails, arguments: task);
                        },
                        onEdit: () {
                          Navigator.pushNamed(context, AppRoutes.editTask, arguments: task);
                        },
                        onDelete: () async {
                          final confirm = await ConfirmationDialog.show(
                            context: context,
                            title: 'Delete Task',
                            message: 'Are you sure you want to delete "${task.title}"? This action cannot be undone.',
                            confirmText: 'Delete',
                            isDestructive: true,
                          );
                          if (confirm == true) {
                            taskActionNotifier.deleteTask(task.id);
                          }
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text('Error loading tasks: $err'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addTask),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildQuickFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primaryContainer,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}
