// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle';

  @override
  String get appSubtitle => 'Pilgrim shuttle booking';

  @override
  String get today => 'Today';

  @override
  String get available => 'Available';

  @override
  String get searchBookingsHint =>
      'Enter the phone number used for the booking.';

  @override
  String get bookingIdLabel => 'Booking id';

  @override
  String get routeLabel => 'Route';

  @override
  String routeName(String origin, String destination) {
    return '$origin – $destination';
  }

  @override
  String get placeNilakkal => 'Nilakkal';

  @override
  String get placePamba => 'Pamba';

  @override
  String get placeErumely => 'Erumely';

  @override
  String get routeSemantics => 'Choose a shuttle route';

  @override
  String dateSemantics(String date) {
    return 'Travel date $date';
  }

  @override
  String tripSemantics(String time, String status) {
    return 'Trip at $time, $status';
  }

  @override
  String seatsLeft(int count) {
    return '$count seats left';
  }

  @override
  String get departed => 'Departed';

  @override
  String get full => 'Full';

  @override
  String get changeTrip => 'Change trip';

  @override
  String get bookSeats => 'Book seats';

  @override
  String get pilgrimName => 'Pilgrim name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get seatCount => 'Number of seats';

  @override
  String get book => 'Book';

  @override
  String get bookingInProgress => 'Booking…';

  @override
  String get tripDeparted => 'This trip has already departed.';

  @override
  String get tripFull => 'This trip is full.';

  @override
  String get cannotBookDeparted =>
      'This trip has already departed and cannot be booked.';

  @override
  String get cannotBookFull => 'This trip is full and cannot be booked.';

  @override
  String get bookingFailedNetwork =>
      'Could not reach the booking service. Please try again.';

  @override
  String bookingSuccess(int seats, String id) {
    return 'Booked $seats seat(s). Booking id $id.';
  }

  @override
  String get routesLoadError => 'Could not load routes. Please try again.';

  @override
  String get tripsLoadError => 'Could not load trips. Please try again.';

  @override
  String get noRoutes => 'No routes are available.';

  @override
  String get noTrips => 'No trips on this date.';

  @override
  String get pickRoute => 'Pick a route to see trips.';

  @override
  String get retry => 'Retry';

  @override
  String get myBookings => 'My bookings';

  @override
  String get findBookings => 'Find';

  @override
  String get noBookings => 'No bookings for this phone number.';

  @override
  String get bookingsLoadError => 'Could not load bookings. Please try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get keepBooking => 'Keep booking';

  @override
  String get cancelConfirmTitle => 'Cancel booking?';

  @override
  String cancelConfirmBody(int seats, String when) {
    return 'Cancel $seats seat(s) on $when?';
  }

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get cannotCancelDeparted =>
      'This trip has already departed, so the booking cannot be cancelled.';

  @override
  String get cancelFailed =>
      'Cancellation failed. The booking is still active.';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get malayalam => 'Malayalam';

  @override
  String get nameRequired => 'Enter the pilgrim name';

  @override
  String get nameTooShort => 'Name must be at least 2 characters';

  @override
  String get phoneRequired => 'Enter a phone number';

  @override
  String get phoneDigits => 'Phone number must be 10 digits';

  @override
  String get phoneInvalid => 'Enter a 10-digit Indian mobile number';

  @override
  String get phoneHelper => 'Enter exactly 10 digits';

  @override
  String get toastBooked => 'Seats booked successfully.';

  @override
  String get toastCancelled => 'Booking cancelled.';

  @override
  String get toastDeparted => 'This trip has already departed.';

  @override
  String get toastFull => 'This trip is full.';

  @override
  String get toastFormInvalid => 'Please fix the highlighted fields.';

  @override
  String get seatsRequired => 'Enter the number of seats';

  @override
  String seatsTooMany(int count) {
    return 'Only $count seats remain on this trip';
  }

  @override
  String get seatWord => 'seat(s)';
}
