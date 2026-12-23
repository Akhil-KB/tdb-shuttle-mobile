import 'dart:math';

import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

/// In-memory stand-in for the temple-board booking backend.
///
/// Every call waits a random 200–1500 ms and fails at [failureRate]
/// (default 20%) by throwing [NetworkException].
class MockShuttleApi implements ShuttleApi {
  MockShuttleApi({
    Random? random,
    this.failureRate = 0.2,
    this.minDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(milliseconds: 1500),
    DateTime Function()? clock,
  })  : _random = random ?? Random(),
        _clock = clock ?? DateTime.now {
    _seed();
  }

  final Random _random;
  final DateTime Function() _clock;
  double failureRate;
  final Duration minDelay;
  final Duration maxDelay;

  final List<ShuttleRoute> _routes = [];
  final Map<String, Trip> _trips = {};
  final Map<String, Booking> _bookings = {};
  final Map<String, Booking> _bookingsByIdempotencyKey = {};
  int _bookingSeq = 0;

  @override
  DateTime get now => _clock().toUtc();

  /// Known trip used by acceptance tests: 10 seats left on NLK-PMB.
  static const String tenSeatTripHint = 'NLK-PMB';

  @override
  Future<List<ShuttleRoute>> getRoutes() async {
    await _simulateNetwork();
    return List<ShuttleRoute>.unmodifiable(_routes);
  }

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    await _simulateNetwork();
    final day = DateTime(date.year, date.month, date.day);
    final trips = _trips.values.where((trip) {
      if (trip.routeId != routeId) return false;
      final tripDay = istCalendarDate(trip.departureAt);
      return tripDay.year == day.year &&
          tripDay.month == day.month &&
          tripDay.day == day.day;
    }).toList()
      ..sort((a, b) => a.departureAt.compareTo(b.departureAt));
    return List<Trip>.unmodifiable(trips);
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) async {
    // Delay first, then write, then maybe drop the response. A retry with the
    // same idempotency key returns the booking that already reached memory.
    await _delayOnly();
    final booking = _createBooking(request);
    if (_shouldFail()) {
      throw const NetworkException();
    }
    return booking;
  }

  @override
  Future<List<Booking>> getBookings(String phone) async {
    await _simulateNetwork();
    final normalized = phone.trim();
    final bookings = _bookings.values
        .where((booking) => booking.phone == normalized)
        .toList()
      ..sort((a, b) => a.departureAt.compareTo(b.departureAt));
    return List<Booking>.unmodifiable(bookings);
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    await _simulateNetwork();
    final existing = _bookings[bookingId];
    if (existing == null) {
      throw const ApiException('Booking not found');
    }
    if (existing.isCancelled) {
      return existing;
    }
    if (existing.hasDeparted(now)) {
      throw const ApiException(
        'This trip has already departed, so the booking cannot be cancelled',
      );
    }
    final trip = _trips[existing.tripId];
    if (trip != null) {
      _trips[trip.id] = trip.copyWith(
        remainingSeats: trip.remainingSeats + existing.seats,
      );
    }
    final cancelled = existing.copyWith(status: BookingStatus.cancelled);
    _bookings[bookingId] = cancelled;
    return cancelled;
  }

  /// Test helper: read a trip without simulating the network.
  Trip? tripById(String tripId) => _trips[tripId];

  /// Test helper: find the seeded trip that still has 10 seats.
  Trip tenSeatTrip() {
    return _trips.values.firstWhere(
      (trip) => trip.routeId == tenSeatTripHint && trip.remainingSeats == 10,
    );
  }

  /// Test helper: confirmed bookings currently stored for [phone].
  List<Booking> storedBookings(String phone) {
    return _bookings.values
        .where((booking) => booking.phone == phone.trim())
        .toList();
  }

  Booking _createBooking(CreateBookingRequest request) {
    final key = request.idempotencyKey.trim();
    if (key.isEmpty) {
      throw const ApiException('Idempotency key is required');
    }
    final replay = _bookingsByIdempotencyKey[key];
    if (replay != null) {
      return replay;
    }

    final name = request.pilgrimName.trim();
    final phone = request.phone.trim();
    if (name.isEmpty) {
      throw const ApiException('Name is required');
    }
    if (phone.isEmpty) {
      throw const ApiException('Phone number is required');
    }
    if (request.seats < 1) {
      throw const ApiException('Book at least one seat');
    }

    final trip = _trips[request.tripId];
    if (trip == null) {
      throw const ApiException('Trip not found');
    }
    if (trip.hasDeparted(now)) {
      throw const ApiException('This trip has already departed');
    }
    if (trip.remainingSeats < request.seats) {
      throw ApiException(
        'Only ${trip.remainingSeats} seats remain on this trip',
      );
    }

    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats - request.seats,
    );
    _bookingSeq += 1;
    final booking = Booking(
      id: 'BKG-$_bookingSeq',
      tripId: trip.id,
      routeId: trip.routeId,
      departureAt: trip.departureAt,
      pilgrimName: name,
      phone: phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
      createdAt: now,
    );
    _bookings[booking.id] = booking;
    _bookingsByIdempotencyKey[key] = booking;
    return booking;
  }

  Future<void> _simulateNetwork() async {
    await _delayOnly();
    if (_shouldFail()) {
      throw const NetworkException();
    }
  }

  Future<void> _delayOnly() async {
    final delay = _delay();
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }

  bool _shouldFail() {
    return failureRate > 0 && _random.nextDouble() < failureRate;
  }

  Duration _delay() {
    final minMs = minDelay.inMilliseconds;
    final maxMs = maxDelay.inMilliseconds;
    if (maxMs <= 0 || maxMs < minMs) {
      return Duration.zero;
    }
    if (minMs == maxMs) {
      return Duration(milliseconds: minMs);
    }
    final span = maxMs - minMs;
    return Duration(milliseconds: minMs + _random.nextInt(span + 1));
  }

  void _seed() {
    _routes.addAll(const [
      ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
      ShuttleRoute(id: 'PMB-NLK', origin: 'Pamba', destination: 'Nilakkal'),
      ShuttleRoute(id: 'ERM-PMB', origin: 'Erumely', destination: 'Pamba'),
    ]);

    final start = istCalendarDate(now);
    const hours = [6, 9, 12, 15, 18];

    for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
      final day = start.add(Duration(days: dayOffset));
      for (final route in _routes) {
        for (final hour in hours) {
          final departure = istWallTimeToUtc(
            year: day.year,
            month: day.month,
            day: day.day,
            hour: hour,
          );
          final id =
              '${route.id}-${day.year}${_two(day.month)}${_two(day.day)}-${_two(hour)}00';
          var remaining = 40;
          if (hour == 6 && dayOffset == 0) {
            remaining = 0; // full morning trip
          } else if (hour == 18 && dayOffset == 2) {
            remaining = 0; // another full trip
          } else if (route.id == 'NLK-PMB' && hour == 9 && dayOffset == 1) {
            remaining = 10; // acceptance-test trip
          } else if (hour == 15) {
            remaining = 4;
          }
          _trips[id] = Trip(
            id: id,
            routeId: route.id,
            departureAt: departure,
            seatCapacity: 40,
            remainingSeats: remaining,
          );
        }
      }
    }
  }

  String _two(int value) => value.toString().padLeft(2, '0');
}
