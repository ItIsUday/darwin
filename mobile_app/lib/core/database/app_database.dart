import 'package:darwin_mobile_app/core/constants/db_constants.dart';
import 'package:darwin_mobile_app/core/database/migrations/migration_registry.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite/sqlite_api.dart';

class AppDatabase {
  AppDatabase({
    DatabaseFactory? databaseFactory,
    String? databasePath,
  })  : _databaseFactory = databaseFactory,
        _databasePath = databasePath;

  final DatabaseFactory? _databaseFactory;
  final String? _databasePath;

  Database? _database;

  Future<Database> get database async {
    final Database? existingDatabase = _database;
    if (existingDatabase != null) {
      return existingDatabase;
    }

    final DatabaseFactory resolvedFactory =
        _databaseFactory ?? sqflite.databaseFactory;
    final String resolvedPath = _databasePath ??
        path.join(
          await sqflite.getDatabasesPath(),
          DatabaseConstants.databaseFileName,
        );

    final Database openedDatabase = await resolvedFactory.openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: DatabaseConstants.databaseVersion,
        onConfigure: (Database database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: onDatabaseCreate,
        onUpgrade: onDatabaseUpgrade,
      ),
    );

    _database = openedDatabase;
    return openedDatabase;
  }

  Future<void> close() async {
    final Database? existingDatabase = _database;
    if (existingDatabase == null) {
      return;
    }

    await existingDatabase.close();
    _database = null;
  }
}
