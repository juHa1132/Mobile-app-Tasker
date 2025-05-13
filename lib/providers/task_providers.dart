import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';

final todayTasksProvider = FutureProvider<List<Task>>((ref) async {
  final taskRepository = ref.watch(taskRepositoryProvider);
  final currentUser = await ref.watch(currentUserProvider.future);

  if (currentUser == null) {
    return [];
  }

  // Get today's date range
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

  try {
    final tasks = await taskRepository.getTasksInDateRange(currentUser.id, startOfDay, endOfDay);

    // Sort tasks by start  date in ascending order
    tasks.sort((a, b) => a.dateStart.compareTo(b.dateStart));

    return tasks;
  } catch (e) {
    // Log error and return empty list
    if (kDebugMode) {
      print('Error fetching today\'s tasks: $e');
    }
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