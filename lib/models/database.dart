import 'package:drift/drift.dart';
// import 'package:flutter/cupertino.dart';
import 'package:uuid/uuid.dart';

class Users extends Table {

  TextColumn get id => text().clientDefault(() => Uuid().v4())();
  TextColumn get email => text().withLength(min: 6, max:255)();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get profileImageUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get lastActive => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class Calendars extends Table {
  TextColumn get id => text().clientDefault(() => Uuid().v4())();
  TextColumn get ownerId => text().references(Users, #id)();
  TextColumn get timeZone => text().nullable()();
  TextColumn get selectedYear => text().nullable()();
  TextColumn get selectedMonth => text().nullable()();
  // TODO: Reference to CalendarEvents
  // TODO: Reference to CalendarReadAccess (usersIdAllowedToRead)
  // TODO: Reference to CalendarWriteAccess (usersIdAllowedToWrite)

}