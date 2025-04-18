import 'calendar_event.dart';

class Calendar {
  final String id;
  final String ownerId;
  final String timeZone;
  final String selectedYear;
  final String selectedMonth;
  final List<CalendarEvent> calendarEvents;
  final List<String> usersIdAllowedToRead;
  final List<String> usersIdAllowedToWrite;

  Calendar({
    required this.id,
    required this.ownerId,
    required this.timeZone,
    required this.selectedYear,
    required this.selectedMonth,
    required this.calendarEvents,
    required this.usersIdAllowedToRead,
    required this.usersIdAllowedToWrite,
  });

  // Conversion from/to JSON
  factory Calendar.fromJson(Map<String, dynamic> json) {
    return Calendar(
      id: json['id'],
      ownerId: json['ownerId'],
      timeZone: json['timeZone'],
      selectedYear: json['selectedYear'],
      selectedMonth: json['selectedMonth'],
      calendarEvents: (json['calendarEvents'] as List?)
        ?.map((event)=> CalendarEvent.fromJson(event))
        .toList() ?? [],
      usersIdAllowedToRead: List<String>.from(json['usersIdAllowedToRead'] ?? []),
      usersIdAllowedToWrite: List<String>.from(json['usersIdAllowedToWrite'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'timeZone': timeZone,
      'selectedYear': selectedYear,
      'selectedMonth': selectedMonth,
      'calendarEvents': calendarEvents,
      'usersIdAllowedToRead': usersIdAllowedToRead,
      'usersIdAllowedToWrite': usersIdAllowedToWrite,
    };
  }
}
