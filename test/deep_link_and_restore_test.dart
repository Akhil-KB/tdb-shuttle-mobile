import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api.dart';
import 'package:tdb_shuttle_mobile/main.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

import 'support/test_app.dart';

class DelayingApi implements ShuttleApi {
  DelayingApi(this.inner);

  final MockShuttleApi inner;
  final Completer<void> firstTripsGate = Completer<void>();
  int tripCalls = 0;

  @override
  DateTime get now => inner.now;

  @override
  Future<List<ShuttleRoute>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    tripCalls += 1;
    if (tripCalls == 1) {
      await firstTripsGate.future;
    }
    return inner.getTrips(routeId, date);
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) {
    return inner.createBooking(request);
  }

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) {
    return inner.cancelBooking(bookingId);
  }
}

void main() {
  testWidgets('deep link opens the requested route and date', (tester) async {
    final api = testApi();
    await pumpApp(
      tester,
      api: api,
      initialLocation: '/trips?route=NLK-PMB&date=2026-12-27',
    );

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('date-2026-12-27')),
    );
    expect(chip.selected, isTrue);
    expect(
      find.byKey(const Key('trips-for-NLK-PMB-2026-12-27')),
      findsOneWidget,
    );
  });

  testWidgets('saved route and date are restored on launch', (tester) async {
    final prefs = await mockPrefs({
      'selected_route_id': 'ERM-PMB',
      'selected_date': '2026-12-25',
    });
    await pumpApp(tester, api: testApi(), prefs: prefs);

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('date-2026-12-25')),
    );
    expect(chip.selected, isTrue);
    expect(
      find.byKey(const Key('trips-for-ERM-PMB-2026-12-25')),
      findsOneWidget,
    );
  });

  testWidgets(
      'a slow response for an earlier selection does not overwrite the current one',
      (tester) async {
    final inner = testApi();
    final api = DelayingApi(inner);
    final prefs = await mockPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => fixedNow),
          shuttleApiProvider.overrideWithValue(api),
          sharedPreferencesProvider.overrideWithValue(prefs),
          incomingSelectionProvider.overrideWithValue(const IncomingSelection()),
        ],
        child: const TdbShuttleApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    final today = istCalendarDate(fixedNow);
    final tomorrow = today.add(const Duration(days: 1));
    await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();

    expect(
      find.byKey(Key('trips-for-NLK-PMB-${formatIstDate(tomorrow)}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('trip-NLK-PMB-${_tripDay(tomorrow)}-0900')),
      findsOneWidget,
    );

    api.firstTripsGate.complete();
    await tester.pumpAndSettle();

    expect(
      find.byKey(Key('trips-for-NLK-PMB-${formatIstDate(tomorrow)}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('trip-NLK-PMB-${_tripDay(today)}-0900')),
      findsNothing,
    );
    expect(
      find.byKey(Key('trip-NLK-PMB-${_tripDay(tomorrow)}-0900')),
      findsOneWidget,
    );
  });
}

String _tripDay(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}$month$day';
}
