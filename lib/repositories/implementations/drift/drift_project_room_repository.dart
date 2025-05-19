import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/repositories/interfaces/project_room_repository.dart';
import '../../../models/database.dart' as drift;
import 'drift_task_repository.dart';

class DriftProjectRoomRepository implements ProjectRoomRepository {
  final drift.AppDatabase _database;
  final DriftTaskRepository _taskRepository;

  DriftProjectRoomRepository(this._database, this._taskRepository);

  @override
  Future<ProjectRoom> createProjectRoom(ProjectRoom projectRoom) async {
    // Konwersja na obiekt Drift
    final companion = drift.ProjectRoomsCompanion(
      id: drift.Value(projectRoom.id),
      title: drift.Value(projectRoom.title),
      description: drift.Value(projectRoom.description),
      adminId: drift.Value(projectRoom.adminId),
      isTemplate: drift.Value(projectRoom.isTemplate),
    );

    // Tworzenie projektu
    await _database.into(_database.projectRooms).insert(companion);

    // Dodawanie administratora jako członka
    await _createProjectMembership(
        projectRoom.id,
        projectRoom.adminId,
        'admin',
        'accepted'
    );

    // Dodawanie zaproszeń dla innych użytkowników
    for (final userId in projectRoom.invitedUsersId) {
      if (userId != projectRoom.adminId) {
        await _createProjectMembership(
            projectRoom.id,
            userId,
            'member',
            'pending'
        );
      }
    }

    // Dodawanie zaakceptowanych członków
    for (final userId in projectRoom.acceptedInvitationUsersId) {
      if (userId != projectRoom.adminId &&
          projectRoom.invitedUsersId.contains(userId)) {
        await _updateMembershipStatus(projectRoom.id, userId, 'accepted');
      }
    }

    return projectRoom;
  }

  @override
  Future<ProjectRoom?> getProjectRoomById(String id) async {
    final query = _database.select(_database.projectRooms)
      ..where((p) => p.id.equals(id));

    final result = await query.getSingleOrNull();

    if (result == null) {
      return null;
    }

    // Pobieranie powiązanych danych
    final tasks = await _taskRepository.getTasksForProject(id);
    final invitedUsers = await getInvitedUsers(id);
    final acceptedUsers = await getAcceptedUsers(id);

    return ProjectRoom(
      id: result.id,
      title: result.title,
      description: result.description,
      tasks: tasks,
      adminId: result.adminId,
      invitedUsersId: invitedUsers,
      acceptedInvitationUsersId: acceptedUsers,
      isTemplate: result.isTemplate,
    );
  }

  @override
  Future<List<ProjectRoom>> getProjectRoomsForUser(String userId) async {
    // Pobieramy ID projektów, w których użytkownik jest członkiem
    final membershipQuery = _database.select(_database.projectMemberships)
      ..where((m) => m.userId.equals(userId));

    final memberships = await membershipQuery.get();
    final projectIds = memberships.map((m) => m.projectId).toList();

    if (projectIds.isEmpty) {
      return [];
    }

    // Pobieramy projekty
    final List<ProjectRoom> projects = [];

    for (final projectId in projectIds) {
      final project = await getProjectRoomById(projectId);
      if (project != null) {
        projects.add(project);
      }
    }

    return projects;
  }

  @override
  Future<void> updateProjectRoomTitle(ProjectRoom projectRoom, String newTitle) async {
    // Aktualizacja projektu
    await (_database.update(_database.projectRooms)
      ..where((p) => p.id.equals(projectRoom.id)))
        .write(
      drift.ProjectRoomsCompanion(
        title: drift.Value(newTitle),
      )
    );


  }

  @override
  Future<ProjectRoom> updateProjectRoom(ProjectRoom projectRoom) async {
    // Aktualizacja projektu
    await (_database.update(_database.projectRooms)
      ..where((p) => p.id.equals(projectRoom.id)))
        .write(
      drift.ProjectRoomsCompanion(
        title: drift.Value(projectRoom.title),
        description: drift.Value(projectRoom.description),
        isTemplate: drift.Value(projectRoom.isTemplate),
      ),
    );

    // Aktualizacja zadań projektu - bardziej złożona operacja, której nie implementujemy w szczegółach
    // W prawdziwej aplikacji musielibyśmy porównać istniejące zadania z nowymi
    // i dodać/usunąć/zaktualizować odpowiednio

    // Aktualizacja członków projektu
    final currentInvitedUsers = await getInvitedUsers(projectRoom.id);
    final currentAcceptedUsers = await getAcceptedUsers(projectRoom.id);

    // Dodaj nowych zaproszonych
    for (final userId in projectRoom.invitedUsersId) {
      if (!currentInvitedUsers.contains(userId)) {
        await inviteUserToProject(projectRoom.id, userId, 'member');
      }
    }

    // Usuń tych, którzy nie są już zaproszeni
    for (final userId in currentInvitedUsers) {
      if (!projectRoom.invitedUsersId.contains(userId) && userId != projectRoom.adminId) {
        await removeUserFromProject(projectRoom.id, userId);
      }
    }

    // Aktualizuj statusy akceptacji
    for (final userId in projectRoom.acceptedInvitationUsersId) {
      if (!currentAcceptedUsers.contains(userId)) {
        await acceptProjectInvitation(projectRoom.id, userId);
      }
    }

    return projectRoom;
  }

  @override
  Future<void> deleteProjectRoom(String id) async {
    return _database.transaction(() async {
      // Usuwanie członków projektu
      await (_database.delete(_database.projectMemberships)
        ..where((m) => m.projectId.equals(id)))
          .go();

      // Aktualizacja powiązanych zadań (ustawienie projectId na null)
      // Zamiast usuwania zadań, tylko odłączamy je od projektu
      final tasksQuery = _database.select(_database.tasks)
        ..where((t) => t.projectId.equals(id));

      final tasks = await tasksQuery.get();

      for (final task in tasks) {
        await (_database.update(_database.tasks)
          ..where((t) => t.id.equals(task.id)))
            .write(
          drift.TasksCompanion(
            projectId: drift.Value(null),
          ),
        );
      }

      // Usuwanie projektu
      await (_database.delete(_database.projectRooms)
        ..where((p) => p.id.equals(id)))
          .go();
    });
  }

  @override
  Future<void> inviteUserToProject(String projectId, String userId, String role) async {
    await _createProjectMembership(projectId, userId, role, 'pending');
  }

  @override
  Future<void> acceptProjectInvitation(String projectId, String userId) async {
    await _updateMembershipStatus(projectId, userId, 'accepted');
  }

  @override
  Future<void> updateUserRole(String projectId, String userId, String role) async {
    final membershipQuery = _database.select(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId))
      ..where((m) => m.userId.equals(userId));

    final membership = await membershipQuery.getSingleOrNull();

    if (membership != null) {
      await (_database.update(_database.projectMemberships)
        ..where((m) => m.id.equals(membership.id)))
          .write(
        drift.ProjectMembershipsCompanion(
          role: drift.Value(role),
        ),
      );
    }
  }

  @override
  Future<void> removeUserFromProject(String projectId, String userId) async {
    await (_database.delete(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId))
      ..where((m) => m.userId.equals(userId)))
        .go();
  }

  @override
  Future<List<String>> getInvitedUsers(String projectId) async {
    final query = _database.select(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId));

    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }

  @override
  Future<List<String>> getAcceptedUsers(String projectId) async {
    final query = _database.select(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId))
      ..where((m) => m.status.equals('accepted'));

    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }

  @override
  Future<void> addTaskToProject(String projectId, String taskId) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId)))
        .write(
      drift.TasksCompanion(
        projectId: drift.Value(projectId),
      ),
    );
  }

  @override
  Future<void> removeTaskFromProject(String projectId, String taskId) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId))
      ..where((t) => t.projectId.equals(projectId)))
        .write(
      drift.TasksCompanion(
        projectId: drift.Value(null),
      ),
    );
  }

  @override
  Future<List<String>> getProjectTaskIds(String projectId) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.projectId.equals(projectId));

    final results = await query.get();
    return results.map((row) => row.id).toList();
  }

  // Metody pomocnicze

  Future<void> _createProjectMembership(
      String projectId, String userId, String role, String status) async {
    // Sprawdź, czy członkostwo już istnieje
    final existingQuery = _database.select(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId))
      ..where((m) => m.userId.equals(userId));

    final existing = await existingQuery.getSingleOrNull();

    if (existing == null) {
      // Tworzenie nowego członkostwa
      final companion = drift.ProjectMembershipsCompanion(
        projectId: drift.Value(projectId),
        userId: drift.Value(userId),
        role: drift.Value(role),
        status: drift.Value(status),
        invitedAt: drift.Value(DateTime.now()),
        joinedAt: drift.Value(status == 'accepted' ? DateTime.now() : null),
      );

      await _database.into(_database.projectMemberships).insert(companion);
    } else {
      // Aktualizacja istniejącego członkostwa
      await (_database.update(_database.projectMemberships)
        ..where((m) => m.id.equals(existing.id)))
          .write(
        drift.ProjectMembershipsCompanion(
          role: drift.Value(role),
          status: drift.Value(status),
          joinedAt: drift.Value(status == 'accepted'
              ? (existing.joinedAt ?? DateTime.now())
              : existing.joinedAt),
        ),
      );
    }
  }

  Future<void> _updateMembershipStatus(
      String projectId, String userId, String status) async {
    final membershipQuery = _database.select(_database.projectMemberships)
      ..where((m) => m.projectId.equals(projectId))
      ..where((m) => m.userId.equals(userId));

    final membership = await membershipQuery.getSingleOrNull();

    if (membership != null) {
      await (_database.update(_database.projectMemberships)
        ..where((m) => m.id.equals(membership.id)))
          .write(
        drift.ProjectMembershipsCompanion(
          status: drift.Value(status),
          joinedAt: drift.Value(status == 'accepted'
              ? DateTime.now()
              : membership.joinedAt),
        ),
      );
    }
  }
}