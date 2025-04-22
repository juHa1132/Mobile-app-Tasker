import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:tasker_ai/models/calendar_event.dart';
import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';
import 'package:tasker_ai/repositories/interfaces/calendar_event_repository.dart';
import '../../../models/database.dart' as drift;

class DriftCalendarEventRepository implements CalendarEventRepository {
  final drift.AppDatabase _database;

  DriftCalendarEventRepository(this._database);

  @override
  Future<CalendarEvent> createEvent(CalendarEvent event) async {
    // Konwersja na JSON dla złożonych typów
    String? recurrenceSettingsJson;
    if (event.recurrenceCustomType != null) {
      recurrenceSettingsJson = jsonEncode(event.recurrenceCustomType!.toJson());
    }

    String? remindersJson;
    if (event.remainderSettings.isNotEmpty) {
      remindersJson = jsonEncode(
          event.remainderSettings.map((settings) => settings.toJson()).toList()
      );
    }

    // Konwersja na obiekt Drift
    final companion = drift.CalendarEventsCompanion(
      id: drift.Value(event.id),
      calendarId: drift.Value(event.id), // Popraw jeśli w twoim modelu jest inne pole
      creatorId: drift.Value(event.taskCreatorId),
      title: drift.Value(event.title),
      description: drift.Value(event.description),
      location: drift.Value(event.location),
      startDateTime: drift.Value(event.startDateTime),
      endDateTime: drift.Value(event.endDateTime),
      allDayEvent: drift.Value(event.allDayEvent),
      recurrenceType: drift.Value(event.recurrenceType.toString().split('.').last),
      isTemplate: drift.Value(event.isTemplate),
      recurrenceSettingsJson: drift.Value(recurrenceSettingsJson),
      remindersJson: drift.Value(remindersJson),
      linkedTaskIds: drift.Value(event.linkedTaskIds.isNotEmpty
          ? jsonEncode(event.linkedTaskIds)
          : null),
    );

    // Zapisanie wydarzenia
    await _database.into(_database.calendarEvents).insert(companion);

    // Zapisanie zaproszeń
    for (final userId in event.invitedUsersId) {
      await _createInvitation(event.id, userId);
    }

    // Zapisanie akceptacji
    for (final userId in event.acceptedInvitationUsersId) {
      await _acceptInvitation(event.id, userId);
    }

    return event;
  }

  @override
  Future<CalendarEvent?> getEventById(String id) async {
    final query = _database.select(_database.calendarEvents)
      ..where((e) => e.id.equals(id));

    final result = await query.getSingleOrNull();

    if (result == null) {
      return null;
    }

    // Pobieranie powiązanych danych
    final invitedUsers = await getInvitedUsers(id);
    final acceptedUsers = await getAcceptedUsers(id);
    final linkedTaskIds = await getLinkedTaskIds(id);

    // Konwersja na model domeny
    return _mapRowToCalendarEvent(
        result,
        invitedUsers,
        acceptedUsers,
        linkedTaskIds
    );
  }

  @override
  Future<List<CalendarEvent>> getEventsForCalendar(String calendarId) async {
    final query = _database.select(_database.calendarEvents)
      ..where((e) => e.calendarId.equals(calendarId));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<CalendarEvent> events = [];

    for (final row in results) {
      final invitedUsers = await getInvitedUsers(row.id);
      final acceptedUsers = await getAcceptedUsers(row.id);
      final linkedTaskIds = await getLinkedTaskIds(row.id);

      events.add(_mapRowToCalendarEvent(
          row,
          invitedUsers,
          acceptedUsers,
          linkedTaskIds
      ));
    }

    return events;
  }

  @override
  Future<List<CalendarEvent>> getEventsInDateRange(
      String calendarId, DateTime start, DateTime end) async {
    final query = _database.select(_database.calendarEvents)
      ..where((e) => e.calendarId.equals(calendarId))
      ..where((e) => e.startDateTime.isBiggerOrEqualValue(start))
      ..where((e) => e.startDateTime.isSmallerOrEqualValue(end));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<CalendarEvent> events = [];

    for (final row in results) {
      final invitedUsers = await getInvitedUsers(row.id);
      final acceptedUsers = await getAcceptedUsers(row.id);
      final linkedTaskIds = await getLinkedTaskIds(row.id);

      events.add(_mapRowToCalendarEvent(
          row,
          invitedUsers,
          acceptedUsers,
          linkedTaskIds
      ));
    }

    return events;
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    // Konwersja na JSON dla złożonych typów
    String? recurrenceSettingsJson;
    if (event.recurrenceCustomType != null) {
      recurrenceSettingsJson = jsonEncode(event.recurrenceCustomType!.toJson());
    }

    String? remindersJson;
    if (event.remainderSettings.isNotEmpty) {
      remindersJson = jsonEncode(
          event.remainderSettings.map((settings) => settings.toJson()).toList()
      );
    }

    // Aktualizacja wydarzenia
    await (_database.update(_database.calendarEvents)
      ..where((e) => e.id.equals(event.id)))
        .write(
      drift.CalendarEventsCompanion(
        title: drift.Value(event.title),
        description: drift.Value(event.description),
        location: drift.Value(event.location),
        startDateTime: drift.Value(event.startDateTime),
        endDateTime: drift.Value(event.endDateTime),
        allDayEvent: drift.Value(event.allDayEvent),
        recurrenceType: drift.Value(event.recurrenceType.toString().split('.').last),
        isTemplate: drift.Value(event.isTemplate),
        recurrenceSettingsJson: drift.Value(recurrenceSettingsJson),
        remindersJson: drift.Value(remindersJson),
        linkedTaskIds: drift.Value(event.linkedTaskIds.isNotEmpty
            ? jsonEncode(event.linkedTaskIds)
            : null),
      ),
    );

    // Aktualizacja zaproszeń i akceptacji
    // Najpierw pobieramy obecne stany
    final currentInvitedUsers = await getInvitedUsers(event.id);
    final currentAcceptedUsers = await getAcceptedUsers(event.id);

    // Usuwamy użytkowników, którzy nie są już zaproszeni
    for (final userId in currentInvitedUsers) {
      if (!event.invitedUsersId.contains(userId)) {
        await _removeInvitation(event.id, userId);
      }
    }

    // Dodajemy nowych zaproszonych użytkowników
    for (final userId in event.invitedUsersId) {
      if (!currentInvitedUsers.contains(userId)) {
        await _createInvitation(event.id, userId);
      }
    }

    // Aktualizujemy akceptacje
    for (final userId in event.acceptedInvitationUsersId) {
      if (!currentAcceptedUsers.contains(userId)) {
        await _acceptInvitation(event.id, userId);
      }
    }

    // Usuwamy akceptacje użytkowników, którzy nie są już zaakceptowani
    for (final userId in currentAcceptedUsers) {
      if (!event.acceptedInvitationUsersId.contains(userId)) {
        await _resetInvitationStatus(event.id, userId);
      }
    }

    return event;
  }

  @override
  Future<void> deleteEvent(String id) async {
    // Usuwanie zaproszeń
    await (_database.delete(_database.eventInvitations)
      ..where((i) => i.eventId.equals(id)))
        .go();

    // Usuwanie wydarzenia
    await (_database.delete(_database.calendarEvents)
      ..where((e) => e.id.equals(id)))
        .go();
  }

  @override
  Future<void> linkTaskToEvent(String eventId, String taskId) async {
    final event = await getEventById(eventId);
    if (event != null) {
      // Dodaj taskId do listy, jeśli jeszcze nie istnieje
      if (!event.linkedTaskIds.contains(taskId)) {
        final updatedTaskIds = List<String>.from(event.linkedTaskIds)..add(taskId);

        await (_database.update(_database.calendarEvents)
          ..where((e) => e.id.equals(eventId)))
            .write(
          drift.CalendarEventsCompanion(
            linkedTaskIds: drift.Value(jsonEncode(updatedTaskIds)),
          ),
        );
      }
    }
  }

  @override
  Future<void> unlinkTaskFromEvent(String eventId, String taskId) async {
    final event = await getEventById(eventId);
    if (event != null) {
      // Usuń taskId z listy, jeśli istnieje
      if (event.linkedTaskIds.contains(taskId)) {
        final updatedTaskIds = List<String>.from(event.linkedTaskIds)
          ..remove(taskId);

        await (_database.update(_database.calendarEvents)
          ..where((e) => e.id.equals(eventId)))
            .write(
          drift.CalendarEventsCompanion(
            linkedTaskIds: drift.Value(
                updatedTaskIds.isNotEmpty ? jsonEncode(updatedTaskIds) : null
            ),
          ),
        );
      }
    }
  }

  @override
  Future<List<String>> getLinkedTaskIds(String eventId) async {
    final query = _database.select(_database.calendarEvents)
      ..where((e) => e.id.equals(eventId));

    final result = await query.getSingleOrNull();

    if (result == null || result.linkedTaskIds == null) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(result.linkedTaskIds!);
      return decoded.cast<String>();
    } catch (e) {
      print('Error parsing linkedTaskIds: $e');
      return [];
    }
  }

  @override
  Future<void> inviteUserToEvent(String eventId, String userId) async {
    await _createInvitation(eventId, userId);
  }

  @override
  Future<void> acceptEventInvitation(String eventId, String userId) async {
    await _acceptInvitation(eventId, userId);
  }

  @override
  Future<void> declineEventInvitation(String eventId, String userId) async {
    await _declineInvitation(eventId, userId);
  }

  @override
  Future<List<String>> getInvitedUsers(String eventId) async {
    final query = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId));

    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }

  @override
  Future<List<String>> getAcceptedUsers(String eventId) async {
    final query = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.status.equals('accepted'));

    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }

  // Metody pomocnicze

  Future<void> _createInvitation(String eventId, String userId) async {
    // Sprawdź, czy zaproszenie już istnieje
    final existingQuery = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.userId.equals(userId));

    final existing = await existingQuery.getSingleOrNull();

    if (existing == null) {
      // Tworzenie nowego zaproszenia
      final companion = drift.EventInvitationsCompanion(
        eventId: drift.Value(eventId),
        userId: drift.Value(userId),
        status: drift.Value('pending'),
        invitedAt: drift.Value(DateTime.now()),
      );

      await _database.into(_database.eventInvitations).insert(companion);
    }
  }

  Future<void> _acceptInvitation(String eventId, String userId) async {
    // Sprawdź, czy zaproszenie istnieje
    final existingQuery = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.userId.equals(userId));

    final existing = await existingQuery.getSingleOrNull();

    if (existing != null) {
      // Aktualizacja statusu zaproszenia
      await (_database.update(_database.eventInvitations)
        ..where((i) => i.id.equals(existing.id)))
          .write(
        drift.EventInvitationsCompanion(
          status: drift.Value('accepted'),
          respondedAt: drift.Value(DateTime.now()),
        ),
      );
    } else {
      // Tworzymy nowe zaproszenie z od razu zaakceptowanym statusem
      final companion = drift.EventInvitationsCompanion(
        eventId: drift.Value(eventId),
        userId: drift.Value(userId),
        status: drift.Value('accepted'),
        invitedAt: drift.Value(DateTime.now()),
        respondedAt: drift.Value(DateTime.now()),
      );

      await _database.into(_database.eventInvitations).insert(companion);
    }
  }

  Future<void> _declineInvitation(String eventId, String userId) async {
    final existingQuery = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.userId.equals(userId));

    final existing = await existingQuery.getSingleOrNull();

    if (existing != null) {
      await (_database.update(_database.eventInvitations)
        ..where((i) => i.id.equals(existing.id)))
          .write(
        drift.EventInvitationsCompanion(
          status: drift.Value('declined'),
          respondedAt: drift.Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> _resetInvitationStatus(String eventId, String userId) async {
    final existingQuery = _database.select(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.userId.equals(userId));

    final existing = await existingQuery.getSingleOrNull();

    if (existing != null) {
      await (_database.update(_database.eventInvitations)
        ..where((i) => i.id.equals(existing.id)))
          .write(
        drift.EventInvitationsCompanion(
          status: drift.Value('pending'),
          respondedAt: drift.Value(null),
        ),
      );
    }
  }

  Future<void> _removeInvitation(String eventId, String userId) async {
    await (_database.delete(_database.eventInvitations)
      ..where((i) => i.eventId.equals(eventId))
      ..where((i) => i.userId.equals(userId)))
        .go();
  }

  // Metoda mapowania z rekordu na model domeny
  CalendarEvent _mapRowToCalendarEvent(
      drift.CalendarEvent row,
      List<String> invitedUsers,
      List<String> acceptedUsers,
      List<String> linkedTaskIds,
      ) {
    // Parsowanie recurrenceCustomType z JSON
    CustomRecurrence? customRecurrence;
    if (row.recurrenceSettingsJson != null && row.recurrenceSettingsJson!.isNotEmpty) {
      try {
        final Map<String, dynamic> recurrenceData = jsonDecode(row.recurrenceSettingsJson!);
        customRecurrence = CustomRecurrence.fromJson(recurrenceData);
      } catch (e) {
        print('Error parsing recurrenceSettingsJson: $e');
      }
    }

    // Parsowanie remainderSettings z JSON
    List<RemainderSettings> remainderSettings = [];
    if (row.remindersJson != null && row.remindersJson!.isNotEmpty) {
      try {
        final List<dynamic> remindersData = jsonDecode(row.remindersJson!);
        remainderSettings = remindersData
            .map((item) => RemainderSettings.fromJson(item))
            .toList();
      } catch (e) {
        print('Error parsing remindersJson: $e');
      }
    }

    // Parsowanie typu powtarzania
    final recurrenceType = RecurrenceType.values.firstWhere(
          (e) => e.toString() == 'RecurrenceType.${row.recurrenceType}',
      orElse: () => RecurrenceType.noRecurrence,
    );

    return CalendarEvent(
      id: row.id,
      taskCreatorId: row.creatorId,
      invitedUsersId: invitedUsers,
      acceptedInvitationUsersId: acceptedUsers,
      title: row.title,
      description: row.description,
      location: row.location,
      startDateTime: row.startDateTime,
      endDateTime: row.endDateTime,
      allDayEvent: row.allDayEvent,
      recurrenceType: recurrenceType,
      recurrenceCustomType: customRecurrence,
      remainderSettings: remainderSettings,
      isTemplate: row.isTemplate,
      linkedTaskIds: linkedTaskIds,
    );
  }
}