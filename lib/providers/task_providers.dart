// lib/providers/task_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/repositories/implementations/drift/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';

// Provider to track when tasks are updated
final taskUpdateNotifierProvider = StateProvider<int>((ref) => 0);

// Provider to get today's tasks for the current user
final todayTasksProvider = FutureProvider<List<Task>>((ref) async {
  // Watch the update notifier to refresh when tasks change
  ref.watch(taskUpdateNotifierProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  final currentUser = await ref.watch(currentUserProvider.future);

  if (currentUser == null) {
    return [];
  }

  // Get today's date range (start of day to end of day)
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

  try {
    // Get tasks in today's date range
    final tasks = await taskRepository.getTasksInDateRange(
      currentUser.id,
      startOfDay,
      endOfDay,
    );

    // Sort tasks by start date in ascending order
    tasks.sort((a, b) => a.dateStart.compareTo(b.dateStart));

    return tasks;
  } catch (e) {
    // Log error and return empty list
    print('Error fetching today\'s tasks: $e');
    return [];
  }
});

// Provider to get completed and total tasks count for today
final todayTasksStatsProvider = FutureProvider<TaskStats>((ref) async {
  final tasks = await ref.watch(todayTasksProvider.future);

  final completed = tasks.where((task) => task.isCompleted).length;
  final total = tasks.length;

  return TaskStats(completed: completed, total: total);
});

class TaskStats {
  final int completed;
  final int total;

  TaskStats({required this.completed, required this.total});

  double get percentage => total == 0 ? 0.0 : (completed / total) * 100;
}

//provider to get all tasks for user
final allTasksProvider = FutureProvider<List<Task>>((ref) async {
  // Watch the update notifier to refresh when tasks change
  ref.watch(taskUpdateNotifierProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  final currentUser = await ref.watch(currentUserProvider.future);

  if (currentUser == null) {
    return [];
  }

  // Get today's

  try {
    // Get tasks in today's date range
    final tasks = await taskRepository.getTasksForUser(
      currentUser.id,
    );

    return tasks;
  } catch (e) {
    // Log error and return empty list
    print('Error fetching today\'s tasks: $e');
    return [];
  }
});