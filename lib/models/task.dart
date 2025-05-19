import 'dart:convert';

import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';

class Task {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final List<String> category;
  final int positionInCategory;
  final TaskPriority priority;
  final List<String> tag;
  final DateTime dateStart;
  final DateTime dateEnd;
  final RecurrenceType recurrenceType;
  final CustomRecurrence? recurrenceCustomType;
  final List<RemainderSettings> remainderSettings;
  final String? projectId;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.isCompleted,
    required this.category,
    required this.positionInCategory,
    required this.priority,
    required this.tag,
    required this.dateStart,
    required this.dateEnd,
    required this.recurrenceType,
    required this.recurrenceCustomType,
    required this.remainderSettings,
    this.projectId,
  });

  // Conversion from/to JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    // Deserializacja recurrenceCustomType
    CustomRecurrence? customRecurrence;
    if (json['recurrenceSettingsJson'] != null && json['recurrenceSettingsJson'].isNotEmpty) {
      try {
        final Map<String, dynamic> recurrenceData = jsonDecode(json['recurrenceSettingsJson']);
        customRecurrence = CustomRecurrence.fromJson(recurrenceData);
      } catch (e) {
        print('Error deserializing recurrenceSettingsJson: $e');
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
        reminders = [];
      }
    }

    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['isCompleted'] ?? false,
      category: List<String>.from(json['category'] ?? []),
      positionInCategory: json['positionInCategory'] ?? 0,
      priority: TaskPriority.values.firstWhere(
            (e) => e.toString() == 'TaskPriority.${json['priority']}',
        orElse: () => TaskPriority.medium,
      ),
      tag: List<String>.from(json['tag'] ?? []),
      dateStart: DateTime.parse(json['dateStart']),
      dateEnd: DateTime.parse(json['dateEnd']),
      recurrenceType: RecurrenceType.values.firstWhere(
            (e) => e.toString() == 'RecurrenceType.${json['recurrenceType']}',
        orElse: () => RecurrenceType.noRecurrence,
      ),
      recurrenceCustomType: customRecurrence,
      remainderSettings: reminders,
      projectId: json['projectId'],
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
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'category': category,
      'positionInCategory': positionInCategory,
      'priority': priority.toString().split('.').last,
      'tag': tag,
      'dateStart': dateStart.toIso8601String(),
      'dateEnd': dateEnd.toIso8601String(),
      'recurrenceType': recurrenceType.toString().split('.').last,
      'recurrenceSettingsJson': recurrenceSettingsJson,
      'remindersJson': remindersJson,
      'projectId': projectId,
    };
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    List<String>? category,
    int? positionInCategory,
    TaskPriority? priority,
    List<String>? tag,
    DateTime? dateStart,
    DateTime? dateEnd,
    RecurrenceType? recurrenceType,
    CustomRecurrence? recurrenceCustomType,
    List<RemainderSettings>? remainderSettings,
    String? projectId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      positionInCategory: positionInCategory ?? this.positionInCategory,
      priority: priority ?? this.priority,
      tag: tag ?? this.tag,
      dateStart: dateStart ?? this.dateStart,
      dateEnd: dateEnd ?? this.dateEnd,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceCustomType: recurrenceCustomType ?? this.recurrenceCustomType,
      remainderSettings: remainderSettings ?? this.remainderSettings,
      projectId: projectId ?? this.projectId,
    );
  }
}

enum TaskPriority { low, medium, high }
