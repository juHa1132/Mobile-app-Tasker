import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/repositories/interfaces/task_repository.dart';

class TestTaskRepository implements TaskRepository {
  final Map<String, Task> _tasks = {};
  final Map<String, String> _taskToUser = {}; // Maps taskId to userId

  @override
  Future<Task> createTask(Task task, String userId) async {
    _tasks[task.id] = task;
    _taskToUser[task.id] = userId;
    return task;
  }

  @override
  Future<Task?> getTaskById(String id) async {
    return _tasks[id];
  }

  @override
  Future<List<Task>> getTasksForUser(String userId) async {
    return _tasks.entries
        .where((entry) => _taskToUser[entry.key] == userId)
        .map((entry) => entry.value)
        .toList();
  }

  @override
  Future<List<Task>> getTasksForProject(String projectId) async {
    return _tasks.entries
        .where((entry) => entry.value.projectId == projectId)
        .map((entry) => entry.value)
        .toList();
  }

  @override
  Future<Task> updateTask(Task task) async {
    _tasks[task.id] = task;
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.remove(id);
    _taskToUser.remove(id);
  }

  @override
  Future<void> markTaskAsCompleted(String taskId, bool isCompleted) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      _tasks[taskId] = task.copyWith(isCompleted: isCompleted);
    }
  }

  @override
  Future<void> updateTaskPriority(String taskId, TaskPriority priority) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      _tasks[taskId] = task.copyWith(priority: priority);
    }
  }

  @override
  Future<void> updateTaskCategory(String taskId, String category) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      _tasks[taskId] = task.copyWith(category: [category]);
    }
  }

  @override
  Future<void> updateTaskPosition(String taskId, int position) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      _tasks[taskId] = task.copyWith(positionInCategory: position);
    }
  }

  @override
  Future<List<Task>> getTasksInDateRange(String userId, DateTime start, DateTime end) async {
    return (await getTasksForUser(userId))
        .where((task) =>
    (task.dateStart.isAfter(start) || task.dateStart.isAtSameMomentAs(start)) &&
        (task.dateStart.isBefore(end) || task.dateStart.isAtSameMomentAs(end)))
        .toList();
  }

  @override
  Future<List<Task>> getTasksByCategory(String userId, String category) async {
    return (await getTasksForUser(userId))
        .where((task) => task.category.contains(category))
        .toList();
  }

  @override
  Future<List<Task>> getTasksByPriority(String userId, TaskPriority priority) async {
    return (await getTasksForUser(userId))
        .where((task) => task.priority == priority)
        .toList();
  }

  @override
  Future<void> addTagToTask(String taskId, String tag) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      final updatedTags = List<String>.from(task.tag);
      if (!updatedTags.contains(tag)) {
        updatedTags.add(tag);
      }
      _tasks[taskId] = task.copyWith(tag: updatedTags);
    }
  }

  @override
  Future<void> removeTagFromTask(String taskId, String tag) async {
    if (_tasks.containsKey(taskId)) {
      final task = _tasks[taskId]!;
      final updatedTags = List<String>.from(task.tag);
      updatedTags.remove(tag);
      _tasks[taskId] = task.copyWith(tag: updatedTags);
    }
  }

  @override
  Future<List<String>> getTaskTags(String taskId) async {
    return _tasks[taskId]?.tag ?? [];
  }
}