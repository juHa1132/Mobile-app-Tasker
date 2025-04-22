// database.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

 part 'database.g.dart'; // Ten plik zostanie wygenerowany przez build_runner

// Tabele

class Users extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get email => text().withLength(max: 255)();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get profileImageUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable().clientDefault(() => DateTime.now())();
  DateTimeColumn get lastActive => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class Calendars extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get ownerId => text().references(Users, #id)();
  TextColumn get timeZone => text()();
  TextColumn get selectedYear => text()();
  TextColumn get selectedMonth => text()();
  TextColumn get name => text().withLength(max: 100).withDefault(const Constant('My Calendar'))();

  @override
  Set<Column> get primaryKey => {id};
}

// Tabela relacji dla dostępu do kalendarza
class CalendarReadAccess extends Table {
  TextColumn get calendarId => text().references(Calendars, #id)();
  TextColumn get userId => text().references(Users, #id)();

  @override
  Set<Column> get primaryKey => {calendarId, userId};
}

class CalendarWriteAccess extends Table {
  TextColumn get calendarId => text().references(Calendars, #id)();
  TextColumn get userId => text().references(Users, #id)();

  @override
  Set<Column> get primaryKey => {calendarId, userId};
}

class CalendarEvents extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get calendarId => text().references(Calendars, #id)();
  TextColumn get creatorId => text().references(Users, #id)();
  TextColumn get title => text().withLength(max: 200)();
  TextColumn get description => text().withLength(max: 1000).nullable()();
  TextColumn get location => text().withLength(max: 255).nullable()();
  DateTimeColumn get startDateTime => dateTime()();
  DateTimeColumn get endDateTime => dateTime()();
  BoolColumn get allDayEvent => boolean()();
  TextColumn get recurrenceType => text().withDefault(const Constant('noRecurrence'))();
  BoolColumn get isTemplate => boolean().withDefault(const Constant(false))();
  TextColumn get recurrenceSettingsJson => text().withLength(max: 2000).nullable()();
  TextColumn get remindersJson => text().withLength(max: 2000).nullable()();

  // Pole dla listy powiązanych zadań (jako JSON)
  TextColumn get linkedTaskIds => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class EventInvitations extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get eventId => text().references(CalendarEvents, #id)();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending, accepted, declined
  DateTimeColumn get invitedAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get respondedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {eventId, userId}
  ];
}

class ProjectRooms extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get title => text().withLength(max: 200)();
  TextColumn get description => text().withLength(max: 1000).nullable()();
  TextColumn get adminId => text().references(Users, #id)();
  BoolColumn get isTemplate => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class ProjectMemberships extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get projectId => text().references(ProjectRooms, #id)();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get role => text().withDefault(const Constant('member'))(); // admin, member, viewer
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending, accepted
  DateTimeColumn get invitedAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get joinedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {projectId, userId}
  ];
}

class Tasks extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get projectId => text().references(ProjectRooms, #id).nullable()();
  TextColumn get creatorId => text().references(Users, #id)();
  TextColumn get title => text().withLength(max: 200)();
  TextColumn get description => text().withLength(max: 1000).nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  // Kategoria jako pojedyncza wartość - dla MVP
  TextColumn get category => text().nullable()();

  // Poprawione: zamiast intDefault używamy intColumn z withDefault
  IntColumn get positionInCategory => integer().withDefault(const Constant(0))();

  TextColumn get priority => text().withDefault(const Constant('medium'))(); // low, medium, high

  // Tagi jako JSON string - dla MVP
  TextColumn get tagsJson => text().nullable()();

  DateTimeColumn get dateStart => dateTime()();
  DateTimeColumn get dateEnd => dateTime()();
  TextColumn get recurrenceType => text().withDefault(const Constant('noRecurrence'))();
  TextColumn get recurrenceSettingsJson => text().withLength(max: 2000).nullable()();
  TextColumn get remindersJson => text().withLength(max: 2000).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Definicja bazy danych
@DriftDatabase(
  tables: [
    Users,
    Calendars,
    CalendarReadAccess,
    CalendarWriteAccess,
    CalendarEvents,
    EventInvitations,
    ProjectRooms,
    ProjectMemberships,
    Tasks,
  ],
)
class AppDatabase extends _$AppDatabase {
   AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) => m.createAll(),
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations when schema changes in future versions
      },
      beforeOpen: (details) async {
        // Enable foreign keys - poprawione
        await customStatement('PRAGMA foreign_keys = ON');

        if (details.wasCreated) {
          // Możemy dodać dane początkowe po utworzeniu bazy
        }
      },
    );
  }

  // Metody pomocnicze do użycia PÓŹNIEJ po wygenerowaniu kodu
  // Te metody będą działać tylko po wygenerowaniu kodu przez build_runner

  // Przykład pobierania kalendarzy użytkownika (do implementacji po generacji kodu)
  Future<List<Calendar>> getCalendarsForUser(String userId) async {
    // Pobieranie kalendarzy użytkownika
    final query = select(calendars)..where((cal) => cal.ownerId.equals(userId));
    return query.get();
  }

  // Przykład pobierania dostępów dla kalendarza (do implementacji po generacji kodu)
  Future<List<String>> getCalendarReadAccessUsers(String calendarId) async {
    final query = select(calendarReadAccess)
      ..where((access) => access.calendarId.equals(calendarId));
    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }

  Future<List<String>> getCalendarWriteAccessUsers(String calendarId) async {
    final query = select(calendarWriteAccess)
      ..where((access) => access.calendarId.equals(calendarId));
    final results = await query.get();
    return results.map((row) => row.userId).toList();
  }
}

// Konfiguracja połączenia z bazą danych
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'taskerai.sqlite'));

    return NativeDatabase(file);
  });
}