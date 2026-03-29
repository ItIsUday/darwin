import 'package:darwin_mobile_app/core/database/migrations/migration_v1.dart';
import 'package:sqflite/sqlite_api.dart';

Future<void> onDatabaseCreate(Database database, int version) async {
  await runMigrationV1(database);
}

Future<void> onDatabaseUpgrade(
  Database database,
  int oldVersion,
  int newVersion,
) async {
  if (oldVersion < 1) {
    await runMigrationV1(database);
  }
}
