import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

MockShuttleApi buildApi({
  double failureRate = 0,
  DateTime? now,
}) {
  return MockShuttleApi(
    random: Random(1),
    failureRate: failureRate,
    minDelay: Duration.zero,
    maxDelay: Duration.zero,
    clock: () => now ?? DateTime.utc(2026, 12, 23, 4, 0), // 09:30 IST
  );
}

void main() {
  test('seeds at least 3 routes and 7 days of trips', () async {
    final api = buildApi();
    final routes = await api.getRoutes();
    expect(routes.length, greaterThanOrEqualTo(3));

    final start = istCalendarDate(api.now);
    for (final route in routes) {
      for (var i = 0; i < 7; i++) {
        final trips = await api.getTrips(route.id, start.add(Duration(days: i)));
        expect(trips, isNotEmpty, reason: '${route.id} day $i');
      }
    }
  });

  test('booking 3 seats on the 10-seat trip leaves 7', () async {
    final api = buildApi();
    final trip = api.tenSeatTrip();
    expect(trip.remainingSeats, 10);

    await api.createBooking(
      CreateBookingRequest(
        tripId: trip.id,
        pilgrimName: 'Meera',
        phone: '9876543210',
        seats: 3,
        idempotencyKey: 'k1',
      ),
    );

    expect(api.tripById(trip.id)!.remainingSeats, 7);
  });

  test('cannot book more seats than remain', () async {
    final api = buildApi();
    final trip = api.tenSeatTrip();
    expect(
      () => api.createBooking(
        CreateBookingRequest(
          tripId: trip.id,
          pilgrimName: 'Meera',
          phone: '9876543210',
          seats: 11,
          idempotencyKey: 'k2',
        ),
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('cannot book a departed trip', () async {
    final api = buildApi();
    final today = istCalendarDate(api.now);
    final trips = await api.getTrips('NLK-PMB', today);
    final departed = trips.firstWhere((trip) => trip.hasDeparted(api.now));
    expect(
      () => api.createBooking(
        CreateBookingRequest(
          tripId: departed.id,
          pilgrimName: 'Meera',
          phone: '9876543210',
          seats: 1,
          idempotencyKey: 'k3',
        ),
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('cancel releases seats', () async {
    final api = buildApi();
    final trip = api.tenSeatTrip();
    final booking = await api.createBooking(
      CreateBookingRequest(
        tripId: trip.id,
        pilgrimName: 'Meera',
        phone: '9876543210',
        seats: 3,
        idempotencyKey: 'k4',
      ),
    );
    expect(api.tripById(trip.id)!.remainingSeats, 7);

    await api.cancelBooking(booking.id);
    expect(api.tripById(trip.id)!.remainingSeats, 10);
    final bookings = await api.getBookings('9876543210');
    expect(bookings.single.isCancelled, isTrue);
  });

  test('failureRate 1 always throws NetworkException', () async {
    final api = buildApi(failureRate: 1);
    expect(api.getRoutes(), throwsA(isA<NetworkException>()));
  });

  test('retry with the same idempotency key does not take seats twice', () async {
    final api = buildApi();
    final trip = api.tenSeatTrip();
    final request = CreateBookingRequest(
      tripId: trip.id,
      pilgrimName: 'Meera',
      phone: '9876543210',
      seats: 3,
      idempotencyKey: 'same-key',
    );

    final first = await api.createBooking(request);
    final second = await api.createBooking(request);

    expect(second.id, first.id);
    expect(api.tripById(trip.id)!.remainingSeats, 7);
    expect(api.storedBookings('9876543210'), hasLength(1));
  });

  test('lost response after a write is safe to retry with the same key', () async {
    final api = buildApi(failureRate: 1);
    final trip = api.tenSeatTrip();
    final request = CreateBookingRequest(
      tripId: trip.id,
      pilgrimName: 'Meera',
      phone: '9876543210',
      seats: 3,
      idempotencyKey: 'lost-response',
    );

    await expectLater(api.createBooking(request), throwsA(isA<NetworkException>()));
    expect(api.tripById(trip.id)!.remainingSeats, 7);
    expect(api.storedBookings('9876543210'), hasLength(1));

    api.failureRate = 0;
    final retry = await api.createBooking(request);
    expect(retry.seats, 3);
    expect(api.tripById(trip.id)!.remainingSeats, 7);
    expect(api.storedBookings('9876543210'), hasLength(1));
  });
}
