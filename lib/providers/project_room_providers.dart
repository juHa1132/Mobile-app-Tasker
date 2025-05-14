import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/repositories/implementations/drift/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';

// Provider to track when project rooms are updated
final projectRoomUpdateNotifierProvider = StateProvider<int>((ref) => 0);

// Provider to get all project rooms for the current user
final userProjectRoomsProvider = FutureProvider<List<ProjectRoom>>((ref) async {
  // Watch the update notifier to refresh when project rooms change
  ref.watch(projectRoomUpdateNotifierProvider);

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
  // You could add a "pinned" field to the ProjectRoom model later
  return projectRooms.first;
});

// Provider to calculate project completion percentage
final projectCompletionProvider = FutureProvider.family<double, String>((ref, projectId) async {
  final projectRoomRepository = ref.watch(projectRoomRepositoryProvider);

  try {
    final projectRoom = await projectRoomRepository.getProjectRoomById(projectId);
    if (projectRoom == null || projectRoom.tasks.isEmpty) {
      return 0.0;
    }

    final completedTasks = projectRoom.tasks.where((task) => task.isCompleted).length;
    final totalTasks = projectRoom.tasks.length;

    return (completedTasks / totalTasks) * 100;
  } catch (e) {
    print('Error calculating project completion: $e');
    return 0.0;
  }
});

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