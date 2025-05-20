import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_init;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:rxdart/subjects.dart';
import 'package:tasker_ai/models/task.dart';

class ReceivedNotification {
  final int id;
  final String? title;
  final String? body;
  final String? payload;

  ReceivedNotification({
    required this.id,
    this.title,
    this.body,
    this.payload,
  });
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  final BehaviorSubject<String?> selectNotificationSubject =
  BehaviorSubject<String?>();

  // Initialize the notification service
  Future<void> init() async {
    await _configureLocalTimeZone();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
        selectNotificationSubject.add(notificationResponse.payload);
      },
    );

    // Request permissions
    await _requestPermissions();
  }

  Future<void> _configureLocalTimeZone() async {
    tz_init.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));
  }

  Future<void> _requestPermissions() async {
    // Request permissions for iOS
    final iOS = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (iOS != null) {
      await iOS.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // Request permissions for Android (for API 33+)
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  // Schedule notification for a task
  Future<void> scheduleTaskReminder(Task task) async {
    // Cancel any existing reminders for this task
    await cancelTaskReminder(task.id);

    // Check if task has any reminders
    if (task.remainderSettings.isEmpty) return;

    for (var reminder in task.remainderSettings) {
      // Calculate when the reminder should fire
      final DateTime scheduledDate = task.dateStart.subtract(
        Duration(minutes: reminder.timeBeforeInMinutes),
      );

      // Skip if reminder time is in the past
      if (scheduledDate.isBefore(DateTime.now())) continue;

      final String taskDescription = task.description != null && task.description!.isNotEmpty
          ? ': ${task.description}'
          : '';

      await flutterLocalNotificationsPlugin.zonedSchedule(
        _generateNotificationId(task.id, reminder.timeBeforeInMinutes),
        'Task Reminder: ${task.title}',
        'Starting in ${_formatReminderTime(reminder.timeBeforeInMinutes)}${taskDescription}',
        tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminder_channel',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            color: _getPriorityColor(task.priority),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: task.id,
      );
    }
  }

  // Cancel a specific task's reminders
  Future<void> cancelTaskReminder(String taskId) async {
    // We don't know how many reminders there might be, so let's use a range
    // This assumes we don't have more than 10 reminders per task
    for (int i = 0; i < 10; i++) {
      await flutterLocalNotificationsPlugin.cancel(
        _generateNotificationId(taskId, i),
      );
    }
  }

  // Generate a unique notification ID for each task reminder
  int _generateNotificationId(String taskId, int minutes) {
    // Create a deterministic ID based on the task ID and reminder time
    // This allows us to identify and cancel specific reminders
    final String combined = '$taskId-$minutes';
    int hash = 0;
    for (var i = 0; i < combined.length; i++) {
      hash = 31 * hash + combined.codeUnitAt(i);
    }
    return hash.abs() % 2147483647; // Ensure it's within 32-bit integer range
  }

  // Format the reminder time to a readable string
  String _formatReminderTime(int minutes) {
    if (minutes < 60) {
      return '$minutes minutes';
    } else if (minutes < 1440) {
      final hours = minutes ~/ 60;
      return '$hours hour${hours > 1 ? 's' : ''}';
    } else {
      final days = minutes ~/ 1440;
      return '$days day${days > 1 ? 's' : ''}';
    }
  }

  // Get color based on task priority
  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  void dispose() {
    selectNotificationSubject.close();
  }
}