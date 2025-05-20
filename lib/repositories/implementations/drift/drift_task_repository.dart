import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';
import 'package:tasker_ai/repositories/interfaces/task_repository.dart';
import '../../../models/database.dart' as drift;
import '../../../services/notification_service.dart';

class DriftTaskRepository implements TaskRepository {
  final drift.AppDatabase _database;
  final NotificationService _notificationService = NotificationService();


  DriftTaskRepository(this._database);

  @override
  Future<Task> createTask(Task task, String userId) async {
    // Konwersja na JSON dla złożonych typów
    String? recurrenceSettingsJson;
    if (task.recurrenceCustomType != null) {
      recurrenceSettingsJson = jsonEncode(task.recurrenceCustomType!.toJson());
    }

    String? remindersJson;
    if (task.remainderSettings.isNotEmpty) {
      remindersJson = jsonEncode(
          task.remainderSettings.map((settings) => settings.toJson()).toList()
      );
    }

    // Konwersja na obiekt Drift
    final companion = drift.TasksCompanion(
      id: drift.Value(task.id),
      title: drift.Value(task.title),
      description: drift.Value(task.description),
      isCompleted: drift.Value(task.isCompleted),
      category: drift.Value(task.category.isNotEmpty ? task.category.first : null),
      positionInCategory: drift.Value(task.positionInCategory),
      priority: drift.Value(task.priority.toString().split('.').last),
      tagsJson: drift.Value(task.tag.isNotEmpty ? jsonEncode(task.tag) : null),
      dateStart: drift.Value(task.dateStart),
      dateEnd: drift.Value(task.dateEnd),
      recurrenceType: drift.Value(task.recurrenceType.toString().split('.').last),
      recurrenceSettingsJson: drift.Value(recurrenceSettingsJson),
      remindersJson: drift.Value(remindersJson),
      projectId: drift.Value(task.projectId), // Can be null if task doesn't belong to a project
      creatorId: drift.Value(userId), // Use the provided userId
    );

    // Zapisanie zadania
    await _database.into(_database.tasks).insert(companion);

    await _notificationService.scheduleTaskReminder(task);


    return task;
  }

  @override
  Future<Task?> getTaskById(String id) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.id.equals(id));

    final result = await query.getSingleOrNull();

    if (result == null) {
      return null;
    }

    // Pobierz tagi
    List<String> tags = _parseTagsFromJson(result.tagsJson);

    return _mapRowToTask(result, tags);
  }

  @override
  Future<List<Task>> getTasksForUser(String userId) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.creatorId.equals(userId));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<Task> tasks = [];

    for (final row in results) {
      List<String> tags = _parseTagsFromJson(row.tagsJson);
      tasks.add(_mapRowToTask(row, tags));
    }

    return tasks;
  }

  @override
  Future<List<Task>> getTasksForProject(String projectId) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.projectId.equals(projectId));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<Task> tasks = [];

    for (final row in results) {
      List<String> tags = _parseTagsFromJson(row.tagsJson);
      tasks.add(_mapRowToTask(row, tags));
    }

    return tasks;
  }

  @override
  Future<Task> updateTask(Task task) async {
    // Konwersja na JSON dla złożonych typów
    String? recurrenceSettingsJson;
    if (task.recurrenceCustomType != null) {
      recurrenceSettingsJson = jsonEncode(task.recurrenceCustomType!.toJson());
    }

    String? remindersJson;
    if (task.remainderSettings.isNotEmpty) {
      remindersJson = jsonEncode(
          task.remainderSettings.map((settings) => settings.toJson()).toList()
      );
    }

    // Aktualizacja zadania
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(task.id)))
        .write(
      drift.TasksCompanion(
        title: drift.Value(task.title),
        description: drift.Value(task.description),
        isCompleted: drift.Value(task.isCompleted),
        category: drift.Value(task.category.isNotEmpty ? task.category.first : null),
        positionInCategory: drift.Value(task.positionInCategory),
        priority: drift.Value(task.priority.toString().split('.').last),
        tagsJson: drift.Value(task.tag.isNotEmpty ? jsonEncode(task.tag) : null),
        dateStart: drift.Value(task.dateStart),
        dateEnd: drift.Value(task.dateEnd),
        recurrenceType: drift.Value(task.recurrenceType.toString().split('.').last),
        recurrenceSettingsJson: drift.Value(recurrenceSettingsJson),
        remindersJson: drift.Value(remindersJson),
      ),
    );

    await _notificationService.scheduleTaskReminder(task);


    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await _notificationService.cancelTaskReminder(id);

    await (_database.delete(_database.tasks)
      ..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Future<void> markTaskAsCompleted(String taskId, bool isCompleted) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId)))
        .write(
      drift.TasksCompanion(
        isCompleted: drift.Value(isCompleted),
      ),
    );
    // If task is completed, cancel its reminders
    if (isCompleted) {
      await _notificationService.cancelTaskReminder(taskId);
    } else {
      // If task is marked as incomplete, reschedule reminders
      final task = await getTaskById(taskId);
      if (task != null) {
        await _notificationService.scheduleTaskReminder(task);
      }
    }
  }

  @override
  Future<void> updateTaskPriority(String taskId, TaskPriority priority) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId)))
        .write(
      drift.TasksCompanion(
        priority: drift.Value(priority.toString().split('.').last),
      ),
    );
  }

  @override
  Future<void> updateTaskCategory(String taskId, String category) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId)))
        .write(
      drift.TasksCompanion(
        category: drift.Value(category),
      ),
    );
  }

  @override
  Future<void> updateTaskPosition(String taskId, int position) async {
    await (_database.update(_database.tasks)
      ..where((t) => t.id.equals(taskId)))
        .write(
      drift.TasksCompanion(
        positionInCategory: drift.Value(position),
      ),
    );
  }

  @override
  Future<List<Task>> getTasksInDateRange(
      String userId, DateTime start, DateTime end) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.creatorId.equals(userId))
      ..where((t) => t.dateStart.isBiggerOrEqualValue(start))
      ..where((t) => t.dateStart.isSmallerOrEqualValue(end));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<Task> tasks = [];

    for (final row in results) {
      List<String> tags = _parseTagsFromJson(row.tagsJson);
      tasks.add(_mapRowToTask(row, tags));
    }

    return tasks;
  }

  @override
  Future<List<Task>> getTasksByCategory(String userId, String category) async {
    final query = _database.select(_database.tasks)
      ..where((t) => t.creatorId.equals(userId))
      ..where((t) => t.category.equals(category));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<Task> tasks = [];

    for (final row in results) {
      List<String> tags = _parseTagsFromJson(row.tagsJson);
      tasks.add(_mapRowToTask(row, tags));
    }

    return tasks;
  }

  @override
  Future<List<Task>> getTasksByPriority(String userId, TaskPriority priority) async {
    final priorityStr = priority.toString().split('.').last;

    final query = _database.select(_database.tasks)
      ..where((t) => t.creatorId.equals(userId))
      ..where((t) => t.priority.equals(priorityStr));

    final results = await query.get();

    // Konwersja wyników na modele domeny
    List<Task> tasks = [];

    for (final row in results) {
      List<String> tags = _parseTagsFromJson(row.tagsJson);
      tasks.add(_mapRowToTask(row, tags));
    }

    return tasks;
  }

  @override
  Future<void> addTagToTask(String taskId, String tag) async {
    final task = await getTaskById(taskId);
    if (task != null) {
      // Dodaj tag do listy, jeśli jeszcze nie istnieje
      if (!task.tag.contains(tag)) {
        final updatedTags = List<String>.from(task.tag)..add(tag);

        await (_database.update(_database.tasks)
          ..where((t) => t.id.equals(taskId)))
            .write(
          drift.TasksCompanion(
            tagsJson: drift.Value(jsonEncode(updatedTags)),
          ),
        );
      }
    }
  }

  @override
  Future<void> removeTagFromTask(String taskId, String tag) async {
    final task = await getTaskById(taskId);
    if (task != null) {
      // Usuń tag z listy, jeśli istnieje
      if (task.tag.contains(tag)) {
        final updatedTags = List<String>.from(task.tag)..remove(tag);

        await (_database.update(_database.tasks)
          ..where((t) => t.id.equals(taskId)))
            .write(
          drift.TasksCompanion(
            tagsJson: drift.Value(
                updatedTags.isNotEmpty ? jsonEncode(updatedTags) : null
            ),
          ),
        );
      }
    }
  }

  @override
  Future<List<String>> getTaskTags(String taskId) async {
    final task = await getTaskById(taskId);
    return task?.tag ?? [];
  }

  // Metody pomocnicze

  List<String> _parseTagsFromJson(String? tagsJson) {
    if (tagsJson == null || tagsJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(tagsJson);
      return decoded.cast<String>();
    } catch (e) {
      print('Error parsing tagsJson: $e');
      return [];
    }
  }

  // Metoda mapowania z rekordu na model domeny
  Task _mapRowToTask(drift.Task row, List<String> tags) {
    // Parsowanie recurrenceCustomType z JSON
    CustomRecurrence? customRecurrence;
    if (row.recurrenceSettingsJson != null && row.recurrenceSettingsJson!.isNotEmpty) {
      try {
        final Map<String, dynamic> recurrenceData = jsonDecode(row.recurrenceSettingsJson!);
        customRecurrence = CustomRecurrence.fromJson(recurrenceData);
      } catch (e) {
        print('Error parsing recurrenceSettingsJson: $e');
      }
    }

    // Parsowanie remainderSettings z JSON
    List<RemainderSettings> remainderSettings = [];
    if (row.remindersJson != null && row.remindersJson!.isNotEmpty) {
      try {
        final List<dynamic> remindersData = jsonDecode(row.remindersJson!);
        remainderSettings = remindersData
            .map((item) => RemainderSettings.fromJson(item))
            .toList();
      } catch (e) {
        print('Error parsing remindersJson: $e');
      }
    }

    // Parsowanie priorytetu
    final priority = TaskPriority.values.firstWhere(
          (e) => e.toString() == 'TaskPriority.${row.priority}',
      orElse: () => TaskPriority.medium,
    );

    // Parsowanie typu powtarzania
    final recurrenceType = RecurrenceType.values.firstWhere(
          (e) => e.toString() == 'RecurrenceType.${row.recurrenceType}',
      orElse: () => RecurrenceType.noRecurrence,
    );

    // Konwersja kategorii na listę (w bazie jest pojedynczą wartością)
    List<String> categories = [];
    if (row.category != null && row.category!.isNotEmpty) {
      categories.add(row.category!);
    }

    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      isCompleted: row.isCompleted,
      category: categories,
      positionInCategory: row.positionInCategory,
      priority: priority,
      tag: tags,
      dateStart: row.dateStart,
      dateEnd: row.dateEnd,
      recurrenceType: recurrenceType,
      recurrenceCustomType: customRecurrence,
      remainderSettings: remainderSettings,
    );
  }
}