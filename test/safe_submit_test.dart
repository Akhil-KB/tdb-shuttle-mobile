import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

import 'support/test_app.dart';

class SlowBookingApi implements ShuttleApi {
  SlowBookingApi(this.inner);

  final MockShuttleApi inner;
  final Completer<void> gate = Completer<void>();
  int bookingCalls = 0;

  @override
  DateTime get now => inner.now;

  @override
  Future<List<ShuttleRoute>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) {
    return inner.getTrips(routeId, date);
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) async {
    bookingCalls += 1;
    await gate.future;
    return inner.createBooking(request);
  }

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) {
    return inner.cancelBooking(bookingId);
  }
}

class FailOnceBookingApi implements ShuttleApi {
  FailOnceBookingApi(this.inner);

  final MockShuttleApi inner;
  int bookingCalls = 0;

  @override
  DateTime get now => inner.now;

  @override
  Future<List<ShuttleRoute>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) {
    return inner.getTrips(routeId, date);
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) async {
    bookingCalls += 1;
    final booking = await inner.createBooking(request);
    if (bookingCalls == 1) {
      throw const NetworkException();
    }
    return booking;
  }

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) {
    return inner.cancelBooking(bookingId);
  }
}

Future<void> _openTenSeatTrip(WidgetTester tester, MockShuttleApi api) async {
  final tomorrow = istCalendarDate(fixedNow).add(const Duration(days: 1));
  await tester.tap(find.byKey(Key('date-${formatIstDate(tomorrow)}')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('trip-${api.tenSeatTrip().id}')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('name-field')), 'Meera Nair');
  await tester.enterText(find.byKey(const Key('phone-field')), '9876543210');
  await tester.enterText(find.byKey(const Key('seats-field')), '3');
}

void main() {
  testWidgets('double-tapping Book creates one booking', (tester) async {
    final inner = testApi();
    final api = SlowBookingApi(inner);
    await pumpApp(tester, api: api);
    await _openTenSeatTrip(tester, inner);

    await tester.ensureVisible(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pump();

    expect(api.bookingCalls, 1);
    api.gate.complete();
    await tester.pumpAndSettle();

    final tripId = inner.storedBookings('9876543210').single.tripId;
    expect(inner.storedBookings('9876543210'), hasLength(1));
    expect(inner.tripById(tripId)!.remainingSeats, 7);
  });

  testWidgets('after a failed booking the form keeps its values and retry succeeds',
      (tester) async {
    final inner = testApi();
    final api = FailOnceBookingApi(inner);
    await pumpApp(tester, api: api);
    await _openTenSeatTrip(tester, inner);

    await tester.ensureVisible(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-error')), findsOneWidget);
    expect(find.text('Meera Nair'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('3'), findsWidgets);

    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-success')), findsOneWidget);
    expect(inner.storedBookings('9876543210'), hasLength(1));
    expect(
      inner.tripById(inner.storedBookings('9876543210').single.tripId)!
          .remainingSeats,
      7,
    );
  });
}
