import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/features/trips/trip_list_page.dart';

void main() {
  runApp(const ProviderScope(child: TdbShuttleApp()));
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
      home: const TripListPage(),
    );
  }
}
