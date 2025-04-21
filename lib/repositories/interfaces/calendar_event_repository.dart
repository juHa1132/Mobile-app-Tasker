import '../../models/calendar_event.dart';

abstract class CalendarEventRepository {
  // Basic CRUD operation
  Future<CalendarEvent> createEvent(CalendarEvent event);
  Future<CalendarEvent?> getEventById(String id);
  Future<List<CalendarEvent>> getEventsForCalendar(String calendarId);
  Future<List<CalendarEvent>> getEventsInDateRange(
      String calendarId, DateTime start, DateTime end);
  Future<CalendarEvent> updateEvent(CalendarEvent event);
  Future<void> deleteEvent(String id);

  // Specific calendar event operation
  Future<void> linkTaskToEvent(String eventId, String taskId);
  Future<void> unlinkTaskFromEvent(String eventId, String taskId);
  Future<List<String>> getLinkedTaskIds(String eventId);

  // Invitation management
  Future<void> inviteUserToEvent(String eventId, String userId);
  Future<void> acceptEventInvitation(String eventId, String userId);
  Future<void> declineEventInvitation(String eventId, String userId);
  Future<List<String>> getInvitedUsers(String eventId);
  Future<List<String>> getAcceptedUsers(String eventId);
}