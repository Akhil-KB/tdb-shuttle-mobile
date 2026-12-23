import 'package:flutter/material.dart';

void main() {
  runApp(const TdbShuttleApp());
}

class TdbShuttleApp extends StatelessWidget {
  const TdbShuttleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TDB Shuttle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B1E3F)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('TDB Shuttle'),
        ),
      ),
    );
  }
}
