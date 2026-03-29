import 'package:flutter/material.dart';

class DarwinApp extends StatelessWidget {
  const DarwinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Darwin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Darwin Phase 3 Bootstrap'),
        ),
      ),
    );
  }
}
