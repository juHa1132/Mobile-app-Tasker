import 'package:tasker_ai/models/calendar.dart';

abstract class CalendarRepository {
  // Basic CRUD operation
  Future<Calendar> createCalendar(Calendar calendar);
  Future<Calendar> getCalendarById(String id);
  Future<List<Calendar>> getCalendarsForUser(String userId);
  Future<Calendar> updateCalendar(Calendar calendar);
  Future<void> deleteCalendar(String id);

  // access operation
  Future<List<String>> getReadAccessUsers(String calendarId);
  Future<List<String>> getWriteAccessUsers(String calendarId);
  Future<void> addReadAccess(String calendarId, String userId);
  Future<void> addWriteAccess(String calendarId, String userId);
  Future<void> removeReadAccess(String calendarId, String userId);
  Future<void> removeWriteAccess(String calendarId, String userId);
  Future<bool> hasReadAccess(String calendarId, String userId);
  Future<bool> hasWriteAccess(String calendarId, String userId);
}