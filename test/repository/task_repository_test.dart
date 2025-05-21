import 'package:flutter_test/flutter_test.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';
import 'package:uuid/uuid.dart';

import 'test_task_repository.dart';

void main() {
  late TestTaskRepository repository;
  late String userId;
  late String projectId;

  setUp(() {
    repository = TestTaskRepository();
    userId = 'test-user-${Uuid().v4()}';
    projectId = 'test-project-${Uuid().v4()}';
  });

  // Helper method to create a test task
  Task createTestTask({
    String? id,
    String title = 'Test Task',
    String? description,
    bool isCompleted = false,
    List<String> category = const ['Test'],
    int positionInCategory = 0,
    TaskPriority priority = TaskPriority.medium,
    List<String> tag = const [],
    DateTime? dateStart,
    DateTime? dateEnd,
    RecurrenceType recurrenceType = RecurrenceType.noRecurrence,
  }) {
    final now = DateTime.now();
    return Task(
      id: id ?? 'task-${Uuid().v4()}',
      title: title,
      description: description,
      isCompleted: isCompleted,
      category: category,
      positionInCategory: positionInCategory,
      priority: priority,
      tag: tag,
      dateStart: dateStart ?? now,
      dateEnd: dateEnd ?? now.add(Duration(hours: 1)),
      recurrenceType: recurrenceType,
      recurrenceCustomType: null,
      remainderSettings: [],
    );
  }

  group('TaskRepository', () {
    test('createTask should add a task and associate it with a user', () async {
      // Arrange
      final task = createTestTask();

      // Act
      await repository.createTask(task, userId);

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask, equals(task));

      final userTasks = await repository.getTasksForUser(userId);
      expect(userTasks, contains(task));
    });

    test('updateTask should update an existing task', () async {
      // Arrange
      final task = createTestTask();
      await repository.createTask(task, userId);

      // Act
      final updatedTask = task.copyWith(
        title: 'Updated Title',
        description: 'Updated Description',
      );
      await repository.updateTask(updatedTask);

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask?.title, equals('Updated Title'));
      expect(retrievedTask?.description, equals('Updated Description'));
    });

    test('deleteTask should remove a task', () async {
      // Arrange
      final task = createTestTask();
      await repository.createTask(task, userId);

      // Act
      await repository.deleteTask(task.id);

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask, isNull);

      final userTasks = await repository.getTasksForUser(userId);
      expect(userTasks, isEmpty);
    });

    test('markTaskAsCompleted should update completion status', () async {
      // Arrange
      final task = createTestTask(isCompleted: false);
      await repository.createTask(task, userId);

      // Act
      await repository.markTaskAsCompleted(task.id, true);

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask?.isCompleted, isTrue);
    });

    test('updateTaskPriority should change task priority', () async {
      // Arrange
      final task = createTestTask(priority: TaskPriority.low);
      await repository.createTask(task, userId);

      // Act
      await repository.updateTaskPriority(task.id, TaskPriority.high);

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask?.priority, equals(TaskPriority.high));
    });

    test('updateTaskCategory should change task category', () async {
      // Arrange
      final task = createTestTask(category: ['Old Category']);
      await repository.createTask(task, userId);

      // Act
      await repository.updateTaskCategory(task.id, 'New Category');

      // Assert
      final retrievedTask = await repository.getTaskById(task.id);
      expect(retrievedTask?.category, contains('New Category'));
    });

    test('getTasksInDateRange should return tasks within the date range', () async {
      // Arrange
      final now = DateTime.now();
      final yesterday = now.subtract(Duration(days: 1));
      final tomorrow = now.add(Duration(days: 1));
      final dayAfterTomorrow = now.add(Duration(days: 2));

      final taskInRange = createTestTask(
        dateStart: now,
        dateEnd: tomorrow,
      );
      final taskOutOfRange = createTestTask(
        dateStart: dayAfterTomorrow,
        dateEnd: dayAfterTomorrow.add(Duration(hours: 1)),
      );

      await repository.createTask(taskInRange, userId);
      await repository.createTask(taskOutOfRange, userId);

      // Act
      final tasksInRange = await repository.getTasksInDateRange(
        userId, yesterday, tomorrow.add(Duration(hours: 1)),
      );

      // Assert
      expect(tasksInRange, contains(taskInRange));
      expect(tasksInRange, isNot(contains(taskOutOfRange)));
    });

    test('getTasksByPriority should return tasks with specified priority', () async {
      // Arrange
      final highPriorityTask = createTestTask(priority: TaskPriority.high);
      final mediumPriorityTask = createTestTask(priority: TaskPriority.medium);

      await repository.createTask(highPriorityTask, userId);
      await repository.createTask(mediumPriorityTask, userId);

      // Act
      final highPriorityTasks = await repository.getTasksByPriority(userId, TaskPriority.high);

      // Assert
      expect(highPriorityTasks, contains(highPriorityTask));
      expect(highPriorityTasks, isNot(contains(mediumPriorityTask)));
    });

    test('addTagToTask and removeTagFromTask should manage task tags', () async {
      // Arrange
      final task = createTestTask(tag: ['existing']);
      await repository.createTask(task, userId);

      // Act - Add tag
      await repository.addTagToTask(task.id, 'newTag');

      // Assert
      var tags = await repository.getTaskTags(task.id);
      expect(tags, contains('existing'));
      expect(tags, contains('newTag'));

      // Act - Remove tag
      await repository.removeTagFromTask(task.id, 'existing');

      // Assert
      tags = await repository.getTaskTags(task.id);
      expect(tags, isNot(contains('existing')));
      expect(tags, contains('newTag'));
    });
  });
}