import 'package:tasker_ai/services/calendar_service.dart';
import 'package:uuid/uuid.dart';

import '../models/calendar_event.dart';
import '../models/recurrence.dart';
import '../models/remainder_settings.dart';

class CalendarViewModel {
  final CalendarService _calendarService = CalendarService();

      Future<CalendarEvent> createEvent({
        required String calendarId,
        required String userId,
        required String title,
        String? description,
        String? location,
        required DateTime startDateTime,
        required DateTime endDateTime,
        required bool allDayEvent,
        required RecurrenceType recurrenceType,
        CustomRecurrence? customRecurrence,
        required List<RemainderSettings> reminders,
      }) async {
        // Creating new event
        final event = CalendarEvent(
          id: Uuid().v4(),
          taskCreatorId: userId,
          invitedUsersId: [],
          acceptedInvitationUsersId: [],
          title: title,
          description: description,
          location: location,
          startDateTime: startDateTime,
          endDateTime: endDateTime,
          allDayEvent: allDayEvent,
          recurrenceType: recurrenceType,
          recurrenceCustomType: customRecurrence,
          remainderSettings: reminders,
          isTemplate: false,
          linkedTaskIds: [],
        );

        return await _calendarService.addEvent(event);
      }
}