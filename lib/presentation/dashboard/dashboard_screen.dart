import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/task_filter_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/task_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index) {
    if (index == 0) return; // Already on Dashboard
    setState(() => _currentIndex = index);
    if (index == 1) {
      Navigator.pushNamed(context, AppRoutes.allTasks);
    } else if (index == 2) {
      Navigator.pushNamed(context, AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final metricsAsync = ref.watch(taskSummaryMetricsProvider);
    final taskActionNotifier = ref.read(taskActionNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(tasksStreamProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormatter.formatFullDate(DateTime.now()),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hello, ${user?.name ?? "Gig Worker"}! 👋',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                      borderRadius: BorderRadius.circular(25),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            (user?.name.isNotEmpty == true)
                                ? user!.name[0].toUpperCase()
                                : 'G',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (query) {
                      ref.read(taskFilterNotifierProvider.notifier).setSearchQuery(query);
                      Navigator.pushNamed(context, AppRoutes.allTasks);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search tasks, deadlines, gigs...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(taskFilterNotifierProvider.notifier).setSearchQuery('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Metrics Section
                metricsAsync.when(
                  data: (metrics) => Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              title: 'Total Tasks',
                              value: '${metrics.totalTasks}',
                              icon: Icons.assignment_outlined,
                              color: AppColors.primary,
                              onTap: () => Navigator.pushNamed(context, AppRoutes.allTasks),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MetricCard(
                              title: 'Completed',
                              value: '${metrics.completedTasks}',
                              subtitle: '${(metrics.completionRate * 100).toInt()}% Done',
                              icon: Icons.check_circle_outline_rounded,
                              color: AppColors.success,
                              onTap: () {
                                ref.read(taskFilterNotifierProvider.notifier).setStatus(true);
                                Navigator.pushNamed(context, AppRoutes.allTasks);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              title: 'Pending Tasks',
                              value: '${metrics.pendingTasks}',
                              icon: Icons.pending_actions_rounded,
                              color: AppColors.warning,
                              onTap: () {
                                ref.read(taskFilterNotifierProvider.notifier).setStatus(false);
                                Navigator.pushNamed(context, AppRoutes.allTasks);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MetricCard(
                              title: "Today's Focus",
                              value: '${metrics.todayTasks.length}',
                              icon: Icons.today_rounded,
                              color: AppColors.secondary,
                              onTap: () {
                                ref.read(taskFilterNotifierProvider.notifier).setDateFilter('today');
                                Navigator.pushNamed(context, AppRoutes.allTasks);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (e, _) => const SizedBox(),
                ),
                const SizedBox(height: 28),

                // Today's Tasks Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Today's Tasks",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(taskFilterNotifierProvider.notifier).setDateFilter('today');
                        Navigator.pushNamed(context, AppRoutes.allTasks);
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                metricsAsync.when(
                  data: (metrics) {
                    if (metrics.todayTasks.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            'No tasks scheduled for today. Great job! 🚀',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: metrics.todayTasks.length > 3 ? 3 : metrics.todayTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = metrics.todayTasks[index];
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
                          onDelete: () {
                            taskActionNotifier.deleteTask(task.id);
                          },
                        );
                      },
                    );
                  },
                  loading: () => const SizedBox(),
                  error: (_, _) => const SizedBox(),
                ),
                const SizedBox(height: 28),

                // Upcoming Tasks Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Upcoming Tasks',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(taskFilterNotifierProvider.notifier).setDateFilter('upcoming');
                        Navigator.pushNamed(context, AppRoutes.allTasks);
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                metricsAsync.when(
                  data: (metrics) {
                    if (metrics.upcomingTasks.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            'No upcoming tasks scheduled yet.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: metrics.upcomingTasks.length > 3 ? 3 : metrics.upcomingTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = metrics.upcomingTasks[index];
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
                          onDelete: () {
                            taskActionNotifier.deleteTask(task.id);
                          },
                        );
                      },
                    );
                  },
                  loading: () => const SizedBox(),
                  error: (_, _) => const SizedBox(),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addTask),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onBottomNavTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: 'All Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
