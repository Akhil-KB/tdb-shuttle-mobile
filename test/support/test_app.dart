import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api.dart';
import 'package:tdb_shuttle_mobile/main.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/routing/app_router.dart';

final fixedNow = DateTime.utc(2026, 12, 23, 4, 0); // 09:30 IST

MockShuttleApi testApi() {
  return MockShuttleApi(
    random: Random(1),
    failureRate: 0,
    minDelay: Duration.zero,
    maxDelay: Duration.zero,
    clock: () => fixedNow,
  );
}

Future<SharedPreferences> mockPrefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> pumpApp(
  WidgetTester tester, {
  required ShuttleApi api,
  SharedPreferences? prefs,
  String initialLocation = '/trips',
}) async {
  final preferences = prefs ?? await mockPrefs();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => fixedNow),
        shuttleApiProvider.overrideWithValue(api),
        sharedPreferencesProvider.overrideWithValue(preferences),
        incomingSelectionProvider.overrideWithValue(
          IncomingSelection(
            routeId: Uri.parse(initialLocation).queryParameters['route'],
            date: parseIsoDate(
              Uri.parse(initialLocation).queryParameters['date'],
            ),
          ),
        ),
      ],
      child: TdbShuttleApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}
