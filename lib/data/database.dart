import 'package:drift/drift.dart';

part 'database.g.dart';

/// App settings and the signed-in session, as key/value pairs. Kept here and
/// not in browser localStorage, which is shared with FinWise.
@DataClassName('MetaRow')
class Meta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Test records of the Device check page. Never synced.
class DeviceChecks extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
}

/// The local database: the source of everything the UI shows.
///
/// A schema change raises [schemaVersion] and adds a migration. Never drop or
/// recreate a table that holds user data.
@DriftDatabase(tables: [Meta, DeviceChecks])
class TwDatabase extends _$TwDatabase {
  TwDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
