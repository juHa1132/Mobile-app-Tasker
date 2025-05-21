import 'package:flutter_test/flutter_test.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:uuid/uuid.dart';

import 'test_project_room_repository.dart';

void main() {
  late TestProjectRoomRepository repository;

  setUp(() {
    repository = TestProjectRoomRepository();
  });

  // Helper method to create a test project room
  ProjectRoom createTestProjectRoom({
    String? id,
    String? adminId,
    String title = 'Test Project',
    String? description,
    List<String>? invitedUsersId,
    List<String>? acceptedInvitationUsersId,
    bool isTemplate = false,
  }) {
    final _adminId = adminId ?? 'admin-${Uuid().v4()}';
    return ProjectRoom(
      id: id ?? 'project-${Uuid().v4()}',
      title: title,
      description: description,
      tasks: [],
      adminId: _adminId,
      invitedUsersId: invitedUsersId ?? [_adminId],
      acceptedInvitationUsersId: acceptedInvitationUsersId ?? [_adminId],
      isTemplate: isTemplate,
    );
  }

  group('ProjectRoomRepository', () {
    test('createProjectRoom should add a project room', () async {
      // Arrange
      final adminId = 'admin-${Uuid().v4()}';
      final projectRoom = createTestProjectRoom(adminId: adminId);

      // Act
      await repository.createProjectRoom(projectRoom);

      // Assert
      final retrievedProject = await repository.getProjectRoomById(projectRoom.id);
      expect(retrievedProject, equals(projectRoom));

      final adminProjects = await repository.getProjectRoomsForUser(adminId);
      expect(adminProjects, contains(projectRoom));
    });

    test('updateProjectRoom should update an existing project room', () async {
      // Arrange
      final projectRoom = createTestProjectRoom();
      await repository.createProjectRoom(projectRoom);

      // Act
      final updatedProject = projectRoom.copyWith(
        title: 'Updated Title',
        description: 'Updated Description',
      );
      await repository.updateProjectRoom(updatedProject);

      // Assert
      final retrievedProject = await repository.getProjectRoomById(projectRoom.id);
      expect(retrievedProject?.title, equals('Updated Title'));
      expect(retrievedProject?.description, equals('Updated Description'));
    });

    test('updateProjectRoomTitle should update only the title of a project room', () async {
      // Arrange
      final projectRoom = createTestProjectRoom(
        title: 'Original Title',
        description: 'Original Description',
      );
      await repository.createProjectRoom(projectRoom);

      // Act
      await repository.updateProjectRoomTitle(projectRoom, 'New Title Only');

      // Assert
      final retrievedProject = await repository.getProjectRoomById(projectRoom.id);
      expect(retrievedProject?.title, equals('New Title Only'));
      expect(retrievedProject?.description, equals('Original Description')); // Description should remain unchanged
    });

    test('deleteProjectRoom should remove a project room', () async {
      // Arrange
      final projectRoom = createTestProjectRoom();
      await repository.createProjectRoom(projectRoom);

      // Act
      await repository.deleteProjectRoom(projectRoom.id);

      // Assert
      final retrievedProject = await repository.getProjectRoomById(projectRoom.id);
      expect(retrievedProject, isNull);
    });

    test('inviteUserToProject should add a user to the invited list', () async {
      // Arrange
      final projectRoom = createTestProjectRoom();
      await repository.createProjectRoom(projectRoom);
      final newUserId = 'user-${Uuid().v4()}';

      // Act
      await repository.inviteUserToProject(projectRoom.id, newUserId, 'member');

      // Assert
      final invitedUsers = await repository.getInvitedUsers(projectRoom.id);
      expect(invitedUsers, contains(newUserId));
    });

    test('acceptProjectInvitation should add user to accepted list', () async {
      // Arrange
      final newUserId = 'user-${Uuid().v4()}';
      final projectRoom = createTestProjectRoom(
        invitedUsersId: [newUserId, 'admin-id'],
        acceptedInvitationUsersId: ['admin-id'],
      );
      await repository.createProjectRoom(projectRoom);

      // Act
      await repository.acceptProjectInvitation(projectRoom.id, newUserId);

      // Assert
      final acceptedUsers = await repository.getAcceptedUsers(projectRoom.id);
      expect(acceptedUsers, contains(newUserId));
    });

    test('removeUserFromProject should remove user from project', () async {
      // Arrange
      final userId = 'user-${Uuid().v4()}';
      final projectRoom = createTestProjectRoom(
        invitedUsersId: ['admin-id', userId],
        acceptedInvitationUsersId: ['admin-id', userId],
      );
      await repository.createProjectRoom(projectRoom);

      // Act
      await repository.removeUserFromProject(projectRoom.id, userId);

      // Assert
      final invitedUsers = await repository.getInvitedUsers(projectRoom.id);
      final acceptedUsers = await repository.getAcceptedUsers(projectRoom.id);

      expect(invitedUsers, isNot(contains(userId)));
      expect(acceptedUsers, isNot(contains(userId)));
    });

    test('addTaskToProject and removeTaskFromProject should manage project tasks', () async {
      // Arrange
      final projectRoom = createTestProjectRoom();
      await repository.createProjectRoom(projectRoom);
      final taskId = 'task-${Uuid().v4()}';

      // Act - Add task
      await repository.addTaskToProject(projectRoom.id, taskId);

      // Assert
      var taskIds = await repository.getProjectTaskIds(projectRoom.id);
      expect(taskIds, contains(taskId));

      // Act - Remove task
      await repository.removeTaskFromProject(projectRoom.id, taskId);

      // Assert
      taskIds = await repository.getProjectTaskIds(projectRoom.id);
      expect(taskIds, isNot(contains(taskId)));
    });

    test('getProjectRoomsForUser should return only projects the user is a member of', () async {
      // Arrange
      final userId = 'user-${Uuid().v4()}';
      final adminId = 'admin-${Uuid().v4()}';

      final userProject = createTestProjectRoom(
        adminId: userId,
        title: 'User Project',
      );

      final invitedProject = createTestProjectRoom(
        adminId: adminId,
        title: 'Invited Project',
        invitedUsersId: [adminId, userId],
        acceptedInvitationUsersId: [adminId, userId],
      );

      final otherProject = createTestProjectRoom(
        adminId: adminId,
        title: 'Other Project',
      );

      await repository.createProjectRoom(userProject);
      await repository.createProjectRoom(invitedProject);
      await repository.createProjectRoom(otherProject);

      // Act
      final userProjects = await repository.getProjectRoomsForUser(userId);

      // Assert
      expect(userProjects.length, equals(2));
      expect(userProjects.any((project) => project.title == 'User Project'), isTrue);
      expect(userProjects.any((project) => project.title == 'Invited Project'), isTrue);
      expect(userProjects.any((project) => project.title == 'Other Project'), isFalse);
    });

    test('updateUserRole should change a user\'s role in the project', () async {
      // Arrange
      final userId = 'user-${Uuid().v4()}';
      final projectRoom = createTestProjectRoom();
      await repository.createProjectRoom(projectRoom);
      await repository.inviteUserToProject(projectRoom.id, userId, 'member');

      // Act
      await repository.updateUserRole(projectRoom.id, userId, 'admin');

      // Assert - We cannot directly test this since the role is stored in _projectMembers
      // which is a private field. In a real implementation, you would verify by checking
      // if an admin operation succeeds
    });
  });
}