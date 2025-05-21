import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/repositories/interfaces/project_room_repository.dart';

class TestProjectRoomRepository implements ProjectRoomRepository {
  final Map<String, ProjectRoom> _projectRooms = {};
  final Map<String, List<String>> _projectTasks = {}; // projectId -> taskIds
  final Map<String, List<String>> _userProjects = {}; // userId -> projectIds
  final Map<String, Map<String, String>> _projectMembers = {}; // projectId -> {userId: role}

  @override
  Future<ProjectRoom> createProjectRoom(ProjectRoom projectRoom) async {
    _projectRooms[projectRoom.id] = projectRoom;

    // Set up admin
    if (!_userProjects.containsKey(projectRoom.adminId)) {
      _userProjects[projectRoom.adminId] = [];
    }
    _userProjects[projectRoom.adminId]!.add(projectRoom.id);

    // Set up invited and accepted users
    for (final userId in projectRoom.invitedUsersId) {
      if (!_userProjects.containsKey(userId)) {
        _userProjects[userId] = [];
      }
      if (!_userProjects[userId]!.contains(projectRoom.id)) {
        _userProjects[userId]!.add(projectRoom.id);
      }
    }

    // Set up project members
    _projectMembers[projectRoom.id] = {};
    _projectMembers[projectRoom.id]![projectRoom.adminId] = 'admin';

    // Set up project tasks
    _projectTasks[projectRoom.id] = [];

    return projectRoom;
  }

  @override
  Future<ProjectRoom?> getProjectRoomById(String id) async {
    return _projectRooms[id];
  }

  @override
  Future<List<ProjectRoom>> getProjectRoomsForUser(String userId) async {
    final projectIds = _userProjects[userId] ?? [];
    return projectIds
        .map((id) => _projectRooms[id])
        .where((project) => project != null)
        .cast<ProjectRoom>()
        .toList();
  }

  @override
  Future<void> updateProjectRoomTitle(ProjectRoom projectRoom, String newTitle) async {
    if (_projectRooms.containsKey(projectRoom.id)) {
      // Create updated project room with new title
      final updatedProject = projectRoom.copyWith(title: newTitle);

      // Save to repository
      _projectRooms[projectRoom.id] = updatedProject;
    }
  }

  @override
  Future<ProjectRoom> updateProjectRoom(ProjectRoom projectRoom) async {
    _projectRooms[projectRoom.id] = projectRoom;

    // Update invited users
    for (final userId in projectRoom.invitedUsersId) {
      if (!_userProjects.containsKey(userId)) {
        _userProjects[userId] = [];
      }
      if (!_userProjects[userId]!.contains(projectRoom.id)) {
        _userProjects[userId]!.add(projectRoom.id);
      }
    }

    return projectRoom;
  }

  @override
  Future<void> deleteProjectRoom(String id) async {
    final projectRoom = _projectRooms[id];
    if (projectRoom != null) {
      _projectRooms.remove(id);
      _projectTasks.remove(id);

      // Remove from user projects
      for (final entry in _userProjects.entries) {
        entry.value.remove(id);
      }

      _projectMembers.remove(id);
    }
  }

  @override
  Future<void> inviteUserToProject(String projectId, String userId, String role) async {
    if (!_userProjects.containsKey(userId)) {
      _userProjects[userId] = [];
    }
    if (!_userProjects[userId]!.contains(projectId)) {
      _userProjects[userId]!.add(projectId);
    }

    if (!_projectMembers.containsKey(projectId)) {
      _projectMembers[projectId] = {};
    }
    _projectMembers[projectId]![userId] = role;

    // Update the project room
    final projectRoom = _projectRooms[projectId];
    if (projectRoom != null) {
      final updatedInvitedUsersId = List<String>.from(projectRoom.invitedUsersId);
      if (!updatedInvitedUsersId.contains(userId)) {
        updatedInvitedUsersId.add(userId);
      }

      _projectRooms[projectId] = projectRoom.copyWith(
        invitedUsersId: updatedInvitedUsersId,
      );
    }
  }

  @override
  Future<void> acceptProjectInvitation(String projectId, String userId) async {
    final projectRoom = _projectRooms[projectId];
    if (projectRoom != null && projectRoom.invitedUsersId.contains(userId)) {
      final updatedAcceptedUsersId = List<String>.from(projectRoom.acceptedInvitationUsersId);
      if (!updatedAcceptedUsersId.contains(userId)) {
        updatedAcceptedUsersId.add(userId);
      }

      _projectRooms[projectId] = projectRoom.copyWith(
        acceptedInvitationUsersId: updatedAcceptedUsersId,
      );
    }
  }

  @override
  Future<void> updateUserRole(String projectId, String userId, String role) async {
    if (_projectMembers.containsKey(projectId)) {
      _projectMembers[projectId]![userId] = role;
    }
  }

  @override
  Future<void> removeUserFromProject(String projectId, String userId) async {
    // Remove from project members
    if (_projectMembers.containsKey(projectId)) {
      _projectMembers[projectId]!.remove(userId);
    }

    // Remove from user projects
    if (_userProjects.containsKey(userId)) {
      _userProjects[userId]!.remove(projectId);
    }

    // Update project room
    final projectRoom = _projectRooms[projectId];
    if (projectRoom != null) {
      final updatedInvitedUsersId = List<String>.from(projectRoom.invitedUsersId);
      updatedInvitedUsersId.remove(userId);

      final updatedAcceptedUsersId = List<String>.from(projectRoom.acceptedInvitationUsersId);
      updatedAcceptedUsersId.remove(userId);

      _projectRooms[projectId] = projectRoom.copyWith(
        invitedUsersId: updatedInvitedUsersId,
        acceptedInvitationUsersId: updatedAcceptedUsersId,
      );
    }
  }

  @override
  Future<List<String>> getInvitedUsers(String projectId) async {
    final projectRoom = _projectRooms[projectId];
    return projectRoom?.invitedUsersId ?? [];
  }

  @override
  Future<List<String>> getAcceptedUsers(String projectId) async {
    final projectRoom = _projectRooms[projectId];
    return projectRoom?.acceptedInvitationUsersId ?? [];
  }

  @override
  Future<void> addTaskToProject(String projectId, String taskId) async {
    if (!_projectTasks.containsKey(projectId)) {
      _projectTasks[projectId] = [];
    }
    if (!_projectTasks[projectId]!.contains(taskId)) {
      _projectTasks[projectId]!.add(taskId);
    }
  }

  @override
  Future<void> removeTaskFromProject(String projectId, String taskId) async {
    if (_projectTasks.containsKey(projectId)) {
      _projectTasks[projectId]!.remove(taskId);
    }
  }

  @override
  Future<List<String>> getProjectTaskIds(String projectId) async {
    return _projectTasks[projectId] ?? [];
  }
}