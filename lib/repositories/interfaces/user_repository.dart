// import '../../models/database.dart';
import 'package:tasker_ai/models/user.dart';

abstract class UserRepository {
  // basic operation CRUD
  Future<User> createUser(User user);
  Future<User?> getUserById(String id);
  Future<User?> getUserByEmail(String email);
  Future<User> updateUser(User user);
  Future<void> deleteUser(String id);

  // specific operation for user
  Future<void> updateLastActive(String userId, DateTime lastActive);
  Future<void> setUserActive(String userId, bool isActive);
  Future<void> addCalendarToUser(String userId, String calendarId);
  Future<void> removeCalendarFromUser(String userId, String calendarId);
  Future<List<String>> getUserCalendarIds(String userId);
}