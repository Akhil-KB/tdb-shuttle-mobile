import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';

abstract class ShuttleApi {
  DateTime get now;

  Future<List<ShuttleRoute>> getRoutes();

  Future<List<Trip>> getTrips(String routeId, DateTime date);

  Future<Booking> createBooking(CreateBookingRequest request);

  Future<List<Booking>> getBookings(String phone);

  Future<Booking> cancelBooking(String bookingId);
}
