import 'package:darwin_mobile_app/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildDatabasePath', () {
    test('returns only the file name on web', () {
      final String resolvedPath = buildDatabasePath(
        isWeb: true,
        databaseDirectory: '/ignored',
        databaseFileName: 'darwin.db',
      );

      expect(resolvedPath, 'darwin.db');
    });

    test('joins the directory and file name off web', () {
      final String resolvedPath = buildDatabasePath(
        isWeb: false,
        databaseDirectory: '/tmp/databases',
        databaseFileName: 'darwin.db',
      );

      expect(resolvedPath, '/tmp/databases/darwin.db');
    });
  });
}
