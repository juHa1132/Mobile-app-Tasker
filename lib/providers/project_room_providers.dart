import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/repositories/implementations/drift/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';

// Single provider to track all updates across the app
// This will be our source of truth for triggering refreshes
final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});

// Data class to hold our app state
class AppState {
  final int projectRoomsVersion;
  final int tasksVersion;

  AppState({
    this.projectRoomsVersion = 0,
    this.tasksVersion = 0,
  });

  AppState copyWith({
    int? projectRoomsVersion,
    int? tasksVersion,
  }) {
    return AppState(
      projectRoomsVersion: projectRoomsVersion ?? this.projectRoomsVersion,
      tasksVersion: tasksVersion ?? this.tasksVersion,
    );
  }
}

// Notifier to manage the app state changes
class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(AppState());

  void incrementProjectRoomsVersion() {
    state = state.copyWith(projectRoomsVersion: state.projectRoomsVersion + 1);
  }

  void incrementTasksVersion() {
    state = state.copyWith(tasksVersion: state.tasksVersion + 1);
  }
}

// Provider to get all project rooms for the current user
final userProjectRoomsProvider = FutureProvider<List<ProjectRoom>>((ref) async {
  // Watch the app state to refresh when project rooms or tasks change
  final appState = ref.watch(appStateProvider);

  final projectRoomRepository = ref.watch(projectRoomRepositoryProvider);
  final currentUser = await ref.watch(currentUserProvider.future);

  if (currentUser == null) {
    return [];
  }

  try {
    // Get all project rooms for the current user
    final projectRooms = await projectRoomRepository.getProjectRoomsForUser(currentUser.id);
    return projectRooms;
  } catch (e) {
    print('Error fetching project rooms: $e');
    return [];
  }
});

// Provider to get the pinned project room (just the first one for now)
final pinnedProjectRoomProvider = FutureProvider<ProjectRoom?>((ref) async {
  final projectRooms = await ref.watch(userProjectRoomsProvider.future);

  if (projectRooms.isEmpty) {
    return null;
  }

  // For now, just return the first project room as "pinned"
  return projectRooms.first;
});

// Clean provider to calculate project completion percentage
final projectCompletionProvider = Provider.family<double, ProjectRoom>((ref, project) {
  // No async operations here - we calculate directly from the provided project
  if (project.tasks.isEmpty) {
    return 0.0;
  }

  final totalTasks = project.tasks.length;
  final completedTasks = project.tasks.where((task) => task.isCompleted).length;

  return (completedTasks / totalTasks) * 100;
});

// Helper class for project statistics
class ProjectRoomStats {
  final int totalTasks;
  final int completedTasks;
  final double completionPercentage;

  ProjectRoomStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.completionPercentage,
  });
}