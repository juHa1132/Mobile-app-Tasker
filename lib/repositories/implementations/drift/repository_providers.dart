import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/repositories/interfaces/user_repository.dart';
import 'package:tasker_ai/repositories/interfaces/calendar_repository.dart';
import 'package:tasker_ai/repositories/interfaces/calendar_event_repository.dart';
import 'package:tasker_ai/repositories/interfaces/project_room_repository.dart';
import 'package:tasker_ai/repositories/interfaces/task_repository.dart';
import 'package:tasker_ai/repositories/implementations/drift/drift_user_repository.dart';
import 'package:tasker_ai/repositories/implementations/drift/drift_calendar_repository.dart';
import 'package:tasker_ai/repositories/implementations/drift/drift_calendar_event_repository.dart';
import 'package:tasker_ai/repositories/implementations/drift/drift_task_repository.dart';
import 'package:tasker_ai/repositories/implementations/drift/drift_project_room_repository.dart';

import '../../../models/database.dart';

// Provider for the database
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

// Provider for task repository
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftTaskRepository(database);
});

// Provider for user repository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftUserRepository(database);
});

// Provider for calendar repository
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftCalendarRepository(database);
});

// Provider for calendar event repository
final calendarEventRepositoryProvider = Provider<CalendarEventRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftCalendarEventRepository(database);
});

// Provider for project room repository
final projectRoomRepositoryProvider = Provider<ProjectRoomRepository>((ref) {
  final database = ref.watch(databaseProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  return DriftProjectRoomRepository(database, taskRepository as DriftTaskRepository);
});