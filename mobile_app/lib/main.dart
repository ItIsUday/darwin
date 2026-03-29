import 'package:darwin_mobile_app/app/app.dart';
import 'package:darwin_mobile_app/core/database/database_factory_initializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDatabaseFactory();
  runApp(const ProviderScope(child: DarwinApp()));
}
