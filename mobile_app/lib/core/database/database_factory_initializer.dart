import 'package:sqflite/sqflite.dart' as sqflite;

import 'database_factory_initializer_stub.dart'
    if (dart.library.js_interop) 'database_factory_initializer_web.dart'
    if (dart.library.io) 'database_factory_initializer_io.dart'
    as factory_initializer;

Future<void> initializeDatabaseFactory() async {
  sqflite.databaseFactory = await factory_initializer.createDatabaseFactory();
}
