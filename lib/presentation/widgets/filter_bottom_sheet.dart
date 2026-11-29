import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_filter_provider.dart';

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(taskFilterNotifierProvider);
    final notifier = ref.read(taskFilterNotifierProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filter & Sort Tasks',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  notifier.resetFilters();
                  Navigator.pop(context);
                },
                child: const Text('Reset All'),
              ),
            ],
          ),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 12),

          // Priority Filter
          const Text(
            'Priority',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: filterState.priority == null,
                onSelected: (_) => notifier.setPriority(null),
              ),
              FilterChip(
                label: const Text('High Priority'),
                selected: filterState.priority == TaskPriority.high,
                onSelected: (_) => notifier.setPriority(TaskPriority.high),
              ),
              FilterChip(
                label: const Text('Medium Priority'),
                selected: filterState.priority == TaskPriority.medium,
                onSelected: (_) => notifier.setPriority(TaskPriority.medium),
              ),
              FilterChip(
                label: const Text('Low Priority'),
                selected: filterState.priority == TaskPriority.low,
                onSelected: (_) => notifier.setPriority(TaskPriority.low),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status Filter
          const Text(
            'Task Status',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: filterState.isCompleted == null,
                onSelected: (_) => notifier.setStatus(null),
              ),
              FilterChip(
                label: const Text('Pending'),
                selected: filterState.isCompleted == false,
                onSelected: (_) => notifier.setStatus(false),
              ),
              FilterChip(
                label: const Text('Completed'),
                selected: filterState.isCompleted == true,
                onSelected: (_) => notifier.setStatus(true),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Sort Options
          const Text(
            'Sort By',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TaskSortOption.values.map((option) {
              return ChoiceChip(
                label: Text(option.label),
                selected: filterState.sortOption == option,
                onSelected: (selected) {
                  if (selected) notifier.setSortOption(option);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
