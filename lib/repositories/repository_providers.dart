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

import '../models/database.dart';

// Provider dla bazy danych
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

// Providery dla poszczególnych repozytoriów
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftUserRepository(database);
});

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftCalendarRepository(database);
});

final calendarEventRepositoryProvider = Provider<CalendarEventRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftCalendarEventRepository(database);
});

// Task repository musi być przed ProjectRoom, bo ProjectRoom używa TaskRepository
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftTaskRepository(database);
});

final projectRoomRepositoryProvider = Provider<ProjectRoomRepository>((ref) {
  final database = ref.watch(databaseProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  return DriftProjectRoomRepository(database, taskRepository as DriftTaskRepository);
});