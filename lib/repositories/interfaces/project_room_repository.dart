import '../../models/project_room.dart';

abstract class ProjectRoomRepository {
  // Podstawowe operacje CRUD
  Future<ProjectRoom> createProjectRoom(ProjectRoom projectRoom);
  Future<ProjectRoom?> getProjectRoomById(String id);
  Future<List<ProjectRoom>> getProjectRoomsForUser(String userId);
  Future<ProjectRoom> updateProjectRoom(ProjectRoom projectRoom);
  Future<void> deleteProjectRoom(String id);
  Future<void> updateProjectRoomTitle(ProjectRoom projectRoom, String newTitle);

  // Operacje członkostwa
  Future<void> inviteUserToProject(String projectId, String userId, String role);
  Future<void> acceptProjectInvitation(String projectId, String userId);
  Future<void> updateUserRole(String projectId, String userId, String role);
  Future<void> removeUserFromProject(String projectId, String userId);
  Future<List<String>> getInvitedUsers(String projectId);
  Future<List<String>> getAcceptedUsers(String projectId);

  // Operacje zadań
  Future<void> addTaskToProject(String projectId, String taskId);
  Future<void> removeTaskFromProject(String projectId, String taskId);
  Future<List<String>> getProjectTaskIds(String projectId);
}