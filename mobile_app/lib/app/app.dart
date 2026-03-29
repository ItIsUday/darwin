import 'package:darwin_mobile_app/app/home_shell.dart';
import 'package:darwin_mobile_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class DarwinApp extends StatelessWidget {
  const DarwinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Darwin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const DarwinHomeShell(),
    );
  }
}
