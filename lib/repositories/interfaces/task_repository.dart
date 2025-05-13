import '../../models/task.dart';

abstract class TaskRepository {
  // Update this method signature to include userId
  Future<Task> createTask(Task task, String userId);

  // ... keep all other methods as they are
  Future<Task?> getTaskById(String id);
  Future<List<Task>> getTasksForUser(String userId);
  Future<List<Task>> getTasksForProject(String projectId);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);

  // Operacje specyficzne dla zadań
  Future<void> markTaskAsCompleted(String taskId, bool isCompleted);
  Future<void> updateTaskPriority(String taskId, TaskPriority priority);
  Future<void> updateTaskCategory(String taskId, String category);
  Future<void> updateTaskPosition(String taskId, int position);
  Future<List<Task>> getTasksInDateRange(String userId, DateTime start, DateTime end);
  Future<List<Task>> getTasksByCategory(String userId, String category);
  Future<List<Task>> getTasksByPriority(String userId, TaskPriority priority);

  // Operacje tagów
  Future<void> addTagToTask(String taskId, String tag);
  Future<void> removeTagFromTask(String taskId, String tag);
  Future<List<String>> getTaskTags(String taskId);
}