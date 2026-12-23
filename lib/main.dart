import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/routing/app_router.dart';

IncomingSelection selectionFromLocation(String location) {
  final uri = Uri.parse(location);
  return IncomingSelection(
    routeId: uri.queryParameters['route'],
    date: parseIsoDate(uri.queryParameters['date']),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final initialLocation =
      WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        incomingSelectionProvider.overrideWithValue(
          selectionFromLocation(initialLocation),
        ),
      ],
      child: TdbShuttleApp(initialLocation: initialLocation),
    ),
  );
}

class TdbShuttleApp extends StatefulWidget {
  const TdbShuttleApp({super.key, this.initialLocation = '/trips'});

  final String initialLocation;

  @override
  State<TdbShuttleApp> createState() => _TdbShuttleAppState();
}

class _TdbShuttleAppState extends State<TdbShuttleApp> {
  late final _router = createRouter(
    initialLocation: widget.initialLocation == '/'
        ? '/trips'
        : widget.initialLocation,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TDB Shuttle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B1E3F)),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
