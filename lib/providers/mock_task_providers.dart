import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';

// Temporary mock provider for testing - replace with real provider later
final mockTodayTasksProvider = FutureProvider<List<Task>>((ref) async {
  // Wait a bit to simulate network delay
  await Future.delayed(const Duration(milliseconds: 500));

  final now = DateTime.now();

  // Create example tasks for today with different times
  final mockTasks = [
    Task(
      id: '1',
      title: 'Morning exercise',
      description: 'Go for a 30-minute run',
      isCompleted: true,
      category: ['Health'],
      positionInCategory: 0,
      priority: TaskPriority.high,
      tag: ['fitness', 'morning'],
      dateStart: DateTime(now.year, now.month, now.day, 7, 0), // 7:00 AM
      dateEnd: DateTime(now.year, now.month, now.day, 7, 30),   // 7:30 AM
      recurrenceType: RecurrenceType.everyDay,
      recurrenceCustomType: null,
      remainderSettings: [
        RemainderSettings(timeBeforeInMinutes: 10),
      ],
    ),
    Task(
      id: '2',
      title: 'Team standup meeting',
      description: 'Daily team synchronization',
      isCompleted: true,
      category: ['Work'],
      positionInCategory: 1,
      priority: TaskPriority.medium,
      tag: ['meeting', 'team'],
      dateStart: DateTime(now.year, now.month, now.day, 9, 0),  // 9:00 AM
      dateEnd: DateTime(now.year, now.month, now.day, 9, 30),   // 9:30 AM
      recurrenceType: RecurrenceType.everyDay,
      recurrenceCustomType: null,
      remainderSettings: [
        RemainderSettings(timeBeforeInMinutes: 5),
      ],
    ),
    Task(
      id: '3',
      title: 'Work on TaskerAI project',
      description: 'Implement the home screen functionality',
      isCompleted: false,
      category: ['Work', 'Development'],
      positionInCategory: 0,
      priority: TaskPriority.high,
      tag: ['coding', 'flutter'],
      dateStart: DateTime(now.year, now.month, now.day, 10, 0), // 10:00 AM
      dateEnd: DateTime(now.year, now.month, now.day, 12, 0),   // 12:00 PM
      recurrenceType: RecurrenceType.noRecurrence,
      recurrenceCustomType: null,
      remainderSettings: [
        RemainderSettings(timeBeforeInMinutes: 15),
      ],
    ),
    Task(
      id: '4',
      title: 'Lunch break',
      description: null,
      isCompleted: false,
      category: ['Personal'],
      positionInCategory: 0,
      priority: TaskPriority.low,
      tag: ['lunch'],
      dateStart: DateTime(now.year, now.month, now.day, 12, 30), // 12:30 PM
      dateEnd: DateTime(now.year, now.month, now.day, 13, 30),   // 1:30 PM
      recurrenceType: RecurrenceType.everyDay,
      recurrenceCustomType: null,
      remainderSettings: [],
    ),
    Task(
      id: '5',
      title: 'Code review',
      description: 'Review pull requests from team members',
      isCompleted: false,
      category: ['Work'],
      positionInCategory: 2,
      priority: TaskPriority.medium,
      tag: ['review', 'collaboration'],
      dateStart: DateTime(now.year, now.month, now.day, 14, 0), // 2:00 PM
      dateEnd: DateTime(now.year, now.month, now.day, 15, 0),   // 3:00 PM
      recurrenceType: RecurrenceType.noRecurrence,
      recurrenceCustomType: null,
      remainderSettings: [
        RemainderSettings(timeBeforeInMinutes: 10),
      ],
    ),
    Task(
      id: '6',
      title: 'Grocery shopping',
      description: 'Buy ingredients for dinner',
      isCompleted: false,
      category: ['Personal'],
      positionInCategory: 1,
      priority: TaskPriority.low,
      tag: ['shopping', 'food'],
      dateStart: DateTime(now.year, now.month, now.day, 17, 0), // 5:00 PM
      dateEnd: DateTime(now.year, now.month, now.day, 18, 0),   // 6:00 PM
      recurrenceType: RecurrenceType.noRecurrence,
      recurrenceCustomType: null,
      remainderSettings: [
        RemainderSettings(timeBeforeInMinutes: 30),
      ],
    ),
  ];

  // Sort by start time (already sorted, but good practice)
  mockTasks.sort((a, b) => a.dateStart.compareTo(b.dateStart));

  return mockTasks;
});

// Mock stats provider
final mockTodayTasksStatsProvider = FutureProvider<TaskStats>((ref) async {
  final tasks = await ref.watch(mockTodayTasksProvider.future);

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