import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/services/notification_service.dart';

final selectedNotificationProvider = StreamProvider<String?>((ref) {
  return NotificationService().selectNotificationSubject.stream;
});