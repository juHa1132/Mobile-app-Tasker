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
  });

  // Conversion from/to JSON
  factory Task.fromJson(Map<String, dynamic> json) {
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
      recurrenceCustomType: json['recurrenceCustomType'] != null
          ? CustomRecurrence.fromJson(json['recurrenceCustomType'])
          : null,
      remainderSettings: (json['remainderSettings'] as List?)
          ?.map((settings) => RemainderSettings.fromJson(settings))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'category': category,
      'positionInCategory': positionInCategory,
      'priority': priority,
      'tag': tag,
      'dateStart': dateStart,
      'dateEnd': dateEnd,
      'recurrenceType': recurrenceType,
      'recurrenceCustomType': recurrenceCustomType,
      'remainderSettings': remainderSettings,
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
    );
  }
}

enum TaskPriority { low, medium, high }
