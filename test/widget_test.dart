import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/main.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

final _fixedNow = DateTime.utc(2026, 12, 23, 4, 0); // 09:30 IST

MockShuttleApi _testApi() {
  return MockShuttleApi(
    random: Random(1),
    failureRate: 0,
    minDelay: Duration.zero,
    maxDelay: Duration.zero,
    clock: () => _fixedNow,
  );
}

Future<void> _pumpApp(WidgetTester tester, MockShuttleApi api) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => _fixedNow),
        shuttleApiProvider.overrideWithValue(api),
      ],
      child: const TdbShuttleApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('booking 3 seats on a trip with 10 remaining shows 7 afterwards',
      (tester) async {
    final api = _testApi();
    await _pumpApp(tester, api);

    final tomorrow = istCalendarDate(_fixedNow).add(const Duration(days: 1));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pumpAndSettle();

    final trip = api.tenSeatTrip();
    expect(trip.remainingSeats, 10);
    await tester.tap(find.byKey(Key('trip-${trip.id}')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('name-field')), 'Meera Nair');
    await tester.enterText(find.byKey(const Key('phone-field')), '9876543210');
    await tester.enterText(find.byKey(const Key('seats-field')), '3');
    await tester.ensureVisible(find.byKey(const Key('book-button')));
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-success')), findsOneWidget);
    expect(find.byKey(const Key('remaining-seats')), findsOneWidget);
    expect(find.text('7 seats left'), findsOneWidget);
    expect(api.tripById(trip.id)!.remainingSeats, 7);
  });

  testWidgets('form does not allow more seats than remain on the trip',
      (tester) async {
    final api = _testApi();
    await _pumpApp(tester, api);

    final tomorrow = istCalendarDate(_fixedNow).add(const Duration(days: 1));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pumpAndSettle();

    final trip = api.tenSeatTrip();
    await tester.tap(find.byKey(Key('trip-${trip.id}')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('name-field')), 'Meera Nair');
    await tester.enterText(find.byKey(const Key('phone-field')), '9876543210');
    await tester.enterText(find.byKey(const Key('seats-field')), '11');
    await tester.ensureVisible(find.byKey(const Key('book-button')));
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.text('Only 10 seats remain on this trip'), findsOneWidget);
    expect(api.tripById(trip.id)!.remainingSeats, 10);
  });
}
