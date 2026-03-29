import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite/sqlite_api.dart';

Future<DatabaseFactory> createDatabaseFactory() async {
  return sqflite.databaseFactory;
}
