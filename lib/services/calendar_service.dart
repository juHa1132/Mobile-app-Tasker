import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:tasker_ai/models/calendar.dart';
import 'package:tasker_ai/models/calendar_event.dart';
import 'package:tasker_ai/services/appwrite_service.dart';

class CalendarService {
  final Databases _databases = AppwriteService.getDatabases();
  final String _databaseId = '680280d10011ad6d1b27';
  final String _calendarCollectionId = '6802810b001ff0f60070';
  final String _eventCollectionId = '6802812f0010a5871779';
  final String _accessCollectionId = '680391e20038612b0441';

  // Download user callendars
  Future<List<Calendar>> getUserCalendars(String userId) async {
    try {
      // Download calendars, where user is owner
      final ownedCalendars = await _databases.listDocuments(
        databaseId: _databaseId,
        collectionId: _calendarCollectionId,
        queries: [
          Query.equal('ownerId', userId)
        ],
      );

      // Download calendars, where user have access
      final accessibleCalendars = await _databases.listDocuments(
        databaseId: _databaseId,
        collectionId: _calendarCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );

      // download calendars details
      List<Document> calendarDocs = ownedCalendars.documents;

      List<String> accessibleCalendarIds = accessibleCalendars.documents
        .map((doc) => doc.data['calendarId'] as String)
        .toList();

      if (accessibleCalendarIds.isNotEmpty) {
        final sharedCalendars = await _databases.listDocuments(
          databaseId: _databaseId,
          collectionId: _calendarCollectionId,
          queries: [
            Query.equal('\$id', accessibleCalendarIds),
          ],
        );

        calendarDocs.addAll(sharedCalendars.documents);
      }

      // Conversion documents to Calendar objects
      return calendarDocs
          .map((doc) => Calendar.fromJson(doc.data))
          .toList();

    } catch (e) {
      print("Error fetching calendars: $e");
      rethrow;
    }
  }

  // Creating new Calendar
  Future<Calendar> createCalendar(Calendar calendar) async {
    try {
      final result = await _databases.createDocument(databaseId: _databaseId, collectionId: _calendarCollectionId, documentId: calendar.id, data: calendar.toJson());

      return Calendar.fromJson(result.data);
    } catch (e) {
      print("Error creating calendar: $e");
      rethrow;
    }
  }

  // Adding events to calendar
  Future<CalendarEvent> addEvent(CalendarEvent event) async {
    try {
      final result = await _databases.createDocument(
        databaseId: _databaseId,
        collectionId: _eventCollectionId,
        documentId: event.id,
        data: event.toJson(),
      );

      return CalendarEvent.fromJson(result.data);
    }catch (e) {
      print('Error adding event: $e');
      rethrow;
    }
  }

  // Downloading events for calendar in date
  Future<List<CalendarEvent>> getCalendarEvents(
      String calendarId,
      DateTime startDate,
      DateTime endDate
      ) async {
    try {
      final result = await _databases.listDocuments(
        databaseId: _databaseId,
        collectionId: _eventCollectionId,
        queries: [
          Query.equal('calendarId', calendarId),
          Query.greaterThanEqual('startDateTime', startDate.toIso8601String()),
          Query.lessThanEqual('startDateTime', endDate.toIso8601String()),
        ],
      );

      return result.documents
          .map((doc) => CalendarEvent.fromJson(doc.data))
          .toList();
    } catch (e) {
      print('Error fetching events: $e');
      rethrow;
    }
  }

  // Update event
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    try {
      final result = await _databases.updateDocument(
        databaseId: _databaseId,
        collectionId: _eventCollectionId,
        documentId: event.id,
        data: event.toJson(),
      );

      return CalendarEvent.fromJson(result.data);
    } catch (e) {
      print('Error updating event: $e');
      rethrow;
    }
  }

  // Adding access to calendar for user
  Future<void> shareCalendarWithUser(
      String calendarId,
      String userId,
      String accessType
      ) async {
    try {
      await _databases.createDocument(
        databaseId: _databaseId,
        collectionId: _accessCollectionId,
        documentId: ID.unique(),
        data: {
          'calendarId': calendarId,
          'userId': userId,
          'accessType': accessType, // "read" lub "write"
        },
      );
    } catch (e) {
      print('Error sharing calendar: $e');
      rethrow;
    }
  }

}

extension CalendarServiceExtension on CalendarService {
  // Delete an event
  Future<void> deleteEvent(String eventId) async {
    try {
      await _databases.deleteDocument(
        databaseId: _databaseId,
        collectionId: _eventCollectionId,
        documentId: eventId,
      );
    } catch (e) {
      print('Error deleting event: $e');
      rethrow;
    }
  }
}