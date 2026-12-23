import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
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

class SlowCancelApi implements ShuttleApi {
  SlowCancelApi(this.inner);

  final MockShuttleApi inner;
  final Completer<void> gate = Completer<void>();

  @override
  DateTime get now => inner.now;

  @override
  Future<List<ShuttleRoute>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) {
    return inner.getTrips(routeId, date);
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) {
    return inner.createBooking(request);
  }

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    await gate.future;
    return inner.cancelBooking(bookingId);
  }
}

class FailingCancelApi implements ShuttleApi {
  FailingCancelApi(this.inner);

  final MockShuttleApi inner;

  @override
  DateTime get now => inner.now;

  @override
  Future<List<ShuttleRoute>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) {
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
    throw const NetworkException();
  }
}

Future<Booking> _bookTenSeatTrip(MockShuttleApi api) {
  return api.createBooking(
    CreateBookingRequest(
      tripId: api.tenSeatTrip().id,
      pilgrimName: 'Meera Nair',
      phone: '9876543210',
      seats: 2,
      idempotencyKey: 'p4-book',
    ),
  );
}

Future<void> _openBookings(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('my-bookings')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('bookings-phone-field')),
    '9876543210',
  );
  await tester.tap(find.byKey(const Key('find-bookings')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cancelling shows the booking as cancelled at once', (tester) async {
    final inner = testApi();
    final booking = await _bookTenSeatTrip(inner);
    final api = SlowCancelApi(inner);
    await pumpApp(tester, api: api);
    await _openBookings(tester);

    await tester.tap(find.byKey(Key('cancel-${booking.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-cancel')));
    await tester.pump();

    expect(find.text('Cancelled'), findsOneWidget);
    expect(inner.storedBookings('9876543210').single.isCancelled, isFalse);

    api.gate.complete();
    await tester.pumpAndSettle();
    expect(inner.storedBookings('9876543210').single.isCancelled, isTrue);
  });

  testWidgets('failed cancellation restores the previous state and shows an error',
      (tester) async {
    final inner = testApi();
    final booking = await _bookTenSeatTrip(inner);
    await pumpApp(tester, api: FailingCancelApi(inner));
    await _openBookings(tester);

    await tester.tap(find.byKey(Key('cancel-${booking.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.byKey(const Key('cancel-error')), findsOneWidget);
    expect(inner.storedBookings('9876543210').single.isCancelled, isFalse);
  });

  testWidgets('a departed booking has no cancel action and shows the reason',
      (tester) async {
    var now = DateTime.utc(2026, 12, 22, 23, 0); // 04:30 IST on 23 Dec
    final api = MockShuttleApi(
      failureRate: 0,
      minDelay: Duration.zero,
      maxDelay: Duration.zero,
      clock: () => now,
    );
    final today = istCalendarDate(now);
    final trip = (await api.getTrips('NLK-PMB', today))
        .firstWhere((item) => item.remainingSeats > 0);
    final booking = await api.createBooking(
      CreateBookingRequest(
        tripId: trip.id,
        pilgrimName: 'Meera Nair',
        phone: '9876543210',
        seats: 1,
        idempotencyKey: 'departed-book',
      ),
    );
    now = DateTime.utc(2026, 12, 23, 6, 0); // 11:30 IST, the 09:00 trip has departed

    final prefs = await mockPrefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          shuttleApiProvider.overrideWithValue(api),
          sharedPreferencesProvider.overrideWithValue(prefs),
          incomingSelectionProvider.overrideWithValue(const IncomingSelection()),
        ],
        child: const TdbShuttleApp(),
      ),
    );
    await tester.pumpAndSettle();
    await _openBookings(tester);

    expect(find.byKey(Key('cancel-${booking.id}')), findsNothing);
    expect(find.byKey(const Key('departed-cancel-reason')), findsOneWidget);
  });
}
