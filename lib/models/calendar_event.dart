import 'dart:convert';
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
  final CustomRecurrence? recurrenceCustomType;
  final List<RemainderSettings> remainderSettings;
  final bool isTemplate;
  final List<String> linkedTaskIds;

  // Patrz kalendarzu to jest zadanie ktore ma byc w tobie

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
    this.recurrenceCustomType,
    required this.remainderSettings,
    required this.isTemplate,
    required this.linkedTaskIds,
});

  // Conversion from/to JSON
  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    // Deserializacja recurrenceCustomType
    CustomRecurrence? customRecurrence;
    if (json['recurrenceSettingsJson'] != null && json['recurrenceSettingsJson'].isNotEmpty) {
      try {
        final Map<String, dynamic> recurrenceData = jsonDecode(json['recurrenceSettingsJson']);
        customRecurrence = CustomRecurrence.fromJson(recurrenceData);
      } catch (e) {
        print('Error deserializing recurrenceSettingsJson: $e');
        // W przypadku błędu, ustawiamy wartość domyślną lub null
        customRecurrence = null;
      }
    }

    // Deserializacja remainderSettings
    List<RemainderSettings> reminders = [];
    if (json['remindersJson'] != null && json['remindersJson'].isNotEmpty) {
      try {
        final List<dynamic> remindersData = jsonDecode(json['remindersJson']);
        reminders = remindersData
            .map((item) => RemainderSettings.fromJson(item))
            .toList();
      } catch (e) {
        print('Error deserializing remindersJson: $e');
        // W przypadku błędu, ustawiamy pustą listę
        reminders = [];
      }
    }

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
      recurrenceCustomType: customRecurrence,
      remainderSettings: reminders,
      isTemplate: json['isTemplate'],
      linkedTaskIds: List<String>.from(json['linkedTaskIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    // Serializacja recurrenceCustomType do JSON
    String? recurrenceSettingsJson;
    if (recurrenceCustomType != null) {
      try {
        recurrenceSettingsJson = jsonEncode(recurrenceCustomType!.toJson());
      } catch (e) {
        print('Error serializing recurrenceCustomType: $e');
        recurrenceSettingsJson = null;
      }
    }

    // Serializacja remainderSettings do JSON
    String? remindersJson;
    if (remainderSettings.isNotEmpty) {
      try {
        remindersJson = jsonEncode(
            remainderSettings.map((settings) => settings.toJson()).toList()
        );
      } catch (e) {
        print('Error serializing remainderSettings: $e');
        remindersJson = null;
      }
    }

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
      'recurrenceSettingsJson': recurrenceSettingsJson,
      'remindersJson': remindersJson,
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
      recurrenceCustomType: recurrenceCustomType ?? recurrenceCustomType,
      remainderSettings: remainderSettings ?? this.remainderSettings,
      isTemplate: isTemplate ?? this.isTemplate,
      linkedTaskIds: linkedTaskIds ?? this.linkedTaskIds,
    );
  }
}