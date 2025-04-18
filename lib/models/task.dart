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
    required this.remainderSettings
  });

  // Conversion from/to JSON
factory Task.fromJson(Map<String, dynamic> json) {
  return Task(id: json['id'], title: json['title'], isCompleted: json['isCompleted'], category: json['category'], positionInCategory: json['positionInCategory'], priority: json['priority'], tag: json['tag'], dateStart: json['dateStart'], dateEnd: json['dateEnd'], recurrenceType: json['recurrenceType'], recurrenceCustomType: json['recurrenceCustomType'], remainderSettings: json['remainderSettings']);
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
    'tag':tag,
    'dateStart': dateStart,
    'dateEnd': dateEnd,
    'recurrenceType': recurrenceType,
    'recurrenceCustomType': recurrenceCustomType,
    'remainderSettings': remainderSettings,
  };
}

}

enum TaskPriority {
  low,
  medium,
  high,
}