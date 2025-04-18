import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';

class CalendarEvent{
  final String id;
  final String taskCreatorId;
  final List<String> invitedUsersId;
  final List<String> acceptedInvitationUsersId;
  final String title;
  final String? description;
  final String? location;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final bool allDayEvent;
  final RecurrenceType recurrenceType;
  final List<CustomRecurrence> customRecurrence;
  final List<RemainderSettings> remainderSettings;
  final bool isTemplate;
  final List<String> linkedTaskIds;

  CalendarEvent({
    required this.id,
    required this.taskCreatorId,
    required this.invitedUsersId,
    required this.acceptedInvitationUsersId,
    required this.title,
    this.description,
    this.location,
    required this.startDateTime,
    required this.endDateTime,
    required this.allDayEvent,
    required this.recurrenceType,
    required this.customRecurrence,
    required this.remainderSettings,
    required this.isTemplate,
    required this.linkedTaskIds,
});

  // Conversion from/to JSON
  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'],
      taskCreatorId: json['taskCreatorId'],
      invitedUsersId: List<String>.from(json['invitedUsersId'] ?? []),
      acceptedInvitationUsersId: List<String>.from(json['acceptedInvitationUsersId'] ?? []),
      title: json['title'],
      description: json['description'],
      location: json['location'],
      startDateTime: DateTime.parse(json['startDateTime']),
      endDateTime: DateTime.parse(json['endDateTime']),
      allDayEvent: json['allDayEvent'],
      recurrenceType: RecurrenceType.values.firstWhere(
            (e) => e.toString() == 'RecurrenceType.${json['recurrenceType']}',
        orElse: () => RecurrenceType.noRecurrence,
      ),
      customRecurrence: (json['customRecurrence'] as List?)
          ?.map((recurrence) => CustomRecurrence.fromJson(recurrence))
          .toList() ?? [],
      remainderSettings: (json['remainderSettings'] as List?)
          ?.map((settings) => RemainderSettings.fromJson(settings))
          .toList() ?? [],
      isTemplate: json['isTemplate'],
      linkedTaskIds: List<String>.from(json['linkedTaskIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskCreatorId': taskCreatorId,
      'invitedUsersId': invitedUsersId,
      'acceptedInvitationUsersId': acceptedInvitationUsersId,
      'title': title,
      'description': description,
      'location': location,
      'startDateTime': startDateTime.toIso8601String(),
      'endDateTime': endDateTime.toIso8601String(),
      'allDayEvent': allDayEvent,
      'recurrenceType': recurrenceType.toString().split('.').last,
      'customRecurrence': customRecurrence.map((recurrence) => recurrence.toJson()).toList(),
      'remainderSettings': remainderSettings.map((settings) => settings.toJson()).toList(),
      'isTemplate': isTemplate,
      'linkedTaskIds': linkedTaskIds,
    };
  }

  CalendarEvent copyWith({
    String? id,
    String? taskCreatorId,
    List<String>? invitedUsersId,
    List<String>? acceptedInvitationUsersId,
    String? title,
    String? description,
    String? location,
    DateTime? startDateTime,
    DateTime? endDateTime,
    bool? allDayEvent,
    RecurrenceType? recurrenceType,
    List<CustomRecurrence>? customRecurrence,
    List<RemainderSettings>? remainderSettings,
    bool? isTemplate,
    List<String>? linkedTaskIds,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      taskCreatorId: taskCreatorId ?? this.taskCreatorId,
      invitedUsersId: invitedUsersId ?? this.invitedUsersId,
      acceptedInvitationUsersId: acceptedInvitationUsersId ?? this.acceptedInvitationUsersId,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      allDayEvent: allDayEvent ?? this.allDayEvent,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      customRecurrence: customRecurrence ?? this.customRecurrence,
      remainderSettings: remainderSettings ?? this.remainderSettings,
      isTemplate: isTemplate ?? this.isTemplate,
      linkedTaskIds: linkedTaskIds ?? this.linkedTaskIds,
    );
  }
}