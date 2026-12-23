import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';

class BookingsState {
  const BookingsState({
    this.phone = '',
    this.bookings = const [],
    this.loading = false,
    this.error,
    this.cancelError,
  });

  final String phone;
  final List<Booking> bookings;
  final bool loading;
  final String? error;
  final String? cancelError;

  BookingsState copyWith({
    String? phone,
    List<Booking>? bookings,
    bool? loading,
    String? error,
    String? cancelError,
    bool clearError = false,
    bool clearCancelError = false,
  }) {
    return BookingsState(
      phone: phone ?? this.phone,
      bookings: bookings ?? this.bookings,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      cancelError: clearCancelError ? null : cancelError ?? this.cancelError,
    );
  }
}

class BookingsNotifier extends Notifier<BookingsState> {
  final Set<String> _cancelling = {};

  @override
  BookingsState build() => const BookingsState();

  Future<void> load(String phone) async {
    state = state.copyWith(
      phone: phone.trim(),
      loading: true,
      clearError: true,
      clearCancelError: true,
    );
    try {
      final bookings =
          await ref.read(shuttleApiProvider).getBookings(phone.trim());
      state = state.copyWith(bookings: bookings, loading: false);
    } on NetworkException {
      state = state.copyWith(
        loading: false,
        error: 'Could not load bookings. Please try again.',
      );
    } on ApiException catch (error) {
      state = state.copyWith(loading: false, error: error.message);
    }
  }

  Future<void> cancel(String bookingId) async {
    if (_cancelling.contains(bookingId)) {
      return;
    }
    _cancelling.add(bookingId);
    final previous = state.bookings;
    Booking? target;
    for (final booking in previous) {
      if (booking.id == bookingId) {
        target = booking;
        break;
      }
    }
    if (target == null) {
      _cancelling.remove(bookingId);
      return;
    }

    final now = ref.read(clockProvider)();
    if (target.hasDeparted(now)) {
      state = state.copyWith(
        cancelError:
            'This trip has already departed, so the booking cannot be cancelled.',
      );
      _cancelling.remove(bookingId);
      return;
    }

    state = state.copyWith(
      bookings: [
        for (final booking in previous)
          if (booking.id == bookingId)
            booking.copyWith(status: BookingStatus.cancelled)
          else
            booking,
      ],
      clearCancelError: true,
    );

    try {
      await ref.read(shuttleApiProvider).cancelBooking(bookingId);
    } on NetworkException {
      state = state.copyWith(
        bookings: previous,
        cancelError: 'Cancellation failed. The booking is still active.',
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        bookings: previous,
        cancelError: error.message,
      );
    } finally {
      _cancelling.remove(bookingId);
    }
  }
}

final bookingsProvider =
    NotifierProvider<BookingsNotifier, BookingsState>(BookingsNotifier.new);
