import 'package:drift/drift.dart';
import 'package:tasker_ai/models/calendar.dart';

import '../../../models/database.dart' as drift;
import '../../interfaces/calendar_repository.dart';

class DriftCalendarRepository implements CalendarRepository {
  final drift.AppDatabase _database;

  DriftCalendarRepository(this._database);

  @override
  Future<Calendar> createCalendar(Calendar calendar) async {
    // Implementacja konwersji modelu Calendar na CalendarsCompanion dla Drift
    final companion = drift.CalendarsCompanion(
      id: Value(calendar.id),
      ownerId: Value(calendar.ownerId),
      timeZone: Value(calendar.timeZone),
      selectedYear: Value(calendar.selectedYear),
      selectedMonth: Value(calendar.selectedMonth),
      name: Value('My Calendar'), // Domyślna wartość lub z modelu
    );

    // Wstawienie do bazy danych
    await _database.into(_database.calendars).insert(companion);

    // Dodanie uprawnień do odczytu/zapisu
    for (final userId in calendar.usersIdAllowedToRead) {
      await addReadAccess(calendar.id, userId);
    }

    for (final userId in calendar.usersIdAllowedToWrite) {
      await addWriteAccess(calendar.id, userId);
    }

    // Zwracamy utworzony kalendarz
    return calendar;
  }

  // Implementacje pozostałych metod...

  @override
  Future<void> addReadAccess(String calendarId, String userId) async {
    final companion = drift.CalendarReadAccessCompanion(
      calendarId: Value(calendarId),
      userId: Value(userId),
    );

    await _database.into(_database.calendarReadAccess).insert(
      companion,
      mode: InsertMode.insertOrIgnore, // Unikamy duplikatów
    );
  }

  @override
  Future<void> addWriteAccess(String calendarId, String userId) {
    // TODO: implement addWriteAccess
    throw UnimplementedError();
  }

  @override
  Future<void> deleteCalendar(String id) {
    // TODO: implement deleteCalendar
    throw UnimplementedError();
  }

  @override
  Future<Calendar> getCalendarById(String id) {
    // TODO: implement getCalendarById
    throw UnimplementedError();
  }

  @override
  Future<List<Calendar>> getCalendarsForUser(String userId) {
    // TODO: implement getCalendarsForUser
    throw UnimplementedError();
  }

  @override
  Future<List<String>> getReadAccessUsers(String calendarId) {
    // TODO: implement getReadAccessUsers
    throw UnimplementedError();
  }

  @override
  Future<List<String>> getWriteAccessUsers(String calendarId) {
    // TODO: implement getWriteAccessUsers
    throw UnimplementedError();
  }

  @override
  Future<bool> hasReadAccess(String calendarId, String userId) {
    // TODO: implement hasReadAccess
    throw UnimplementedError();
  }

  @override
  Future<bool> hasWriteAccess(String calendarId, String userId) {
    // TODO: implement hasWriteAccess
    throw UnimplementedError();
  }

  @override
  Future<void> removeReadAccess(String calendarId, String userId) {
    // TODO: implement removeReadAccess
    throw UnimplementedError();
  }

  @override
  Future<void> removeWriteAccess(String calendarId, String userId) {
    // TODO: implement removeWriteAccess
    throw UnimplementedError();
  }

  @override
  Future<Calendar> updateCalendar(Calendar calendar) {
    // TODO: implement updateCalendar
    throw UnimplementedError();
  }
}