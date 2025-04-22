import 'package:drift/drift.dart';
import 'package:tasker_ai/models/user.dart';

import '../../../models/database.dart' as drift;
import '../../interfaces/user_repository.dart';

class DriftUserRepository implements UserRepository {
  final drift.AppDatabase _database;

  DriftUserRepository(this._database);

  @override
  Future<User> createUser(User user) async {
    final companion = drift.UsersCompanion(
      id: Value(user.id),
      email: Value(user.email),
      name: Value(user.name),
      profileImageUrl: Value(user.profileImageUrl),
      isActive: Value(user.isActive),
      createdAt: Value(user.createdAt),
      lastActive: Value(user.lastActive),
    );

    await _database.into(_database.users).insert(companion);

    return user;
  }

  @override
  Future<User?> getUserById(String id) async {
    final query = _database.select(_database.users)
      ..where((u) => u.id.equals(id));

    final result = await query.getSingleOrNull();

    if (result == null) {
      return null;
    }

    return User(
      id: result.id,
      email: result.email,
      name: result.name,
      profileImageUrl: result.profileImageUrl,
      connectedCalendarsIds: await _getUserCalendarIds(id),
      createdAt: result.createdAt,
      lastActive: result.lastActive,
      isActive: result.isActive,
    );
  }

  Future<List<String>> _getUserCalendarIds(String userId) async {
    final query = _database.select(_database.calendars)
      ..where((c) => c.ownerId.equals(userId));

    final results = await query.get();
    return results.map((row) => row.id).toList();
  }

  @override
  Future<void> addCalendarToUser(String userId, String calendarId) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteUser(String id) {
    throw UnimplementedError();
  }

  @override
  Future<User?> getUserByEmail(String email) async {
    final query = _database.select(_database.users)
      ..where((u) => u.email.equals(email));

    final result = await query.getSingleOrNull();

    if (result == null) {
      return null;
    }

    return User(
      id: result.id,
      email: result.email,
      name: result.name,
      profileImageUrl: result.profileImageUrl,
      connectedCalendarsIds: await _getUserCalendarIds(result.id),
      createdAt: result.createdAt,
      lastActive: result.lastActive,
      isActive: result.isActive,
    );
  }

  @override
  Future<List<String>> getUserCalendarIds(String userId) {
    throw UnimplementedError();
  }

  @override
  Future<void> removeCalendarFromUser(String userId, String calendarId) {
    throw UnimplementedError();
  }

  @override
  Future<void> setUserActive(String userId, bool isActive) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateLastActive(String userId, DateTime lastActive) {
    throw UnimplementedError();
  }

  @override
  Future<User> updateUser(User user) {
    throw UnimplementedError();
  }
}