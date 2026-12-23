import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/providers/trips_notifier.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';
import 'package:tdb_shuttle_mobile/validation/booking_validators.dart';

class BookingForm extends ConsumerStatefulWidget {
  const BookingForm({super.key, required this.trip});

  final Trip trip;

  @override
  ConsumerState<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');

  bool _submitting = false;
  String? _error;
  String? _success;
  String _idempotencyKey = const Uuid().v4();

  @override
  void didUpdateWidget(covariant BookingForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip.id != widget.trip.id) {
      _error = null;
      _success = null;
      _idempotencyKey = const Uuid().v4();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    setState(() {
      _error = null;
      _success = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final now = ref.read(clockProvider)();
    if (!widget.trip.canBook(now)) {
      setState(() {
        _error = widget.trip.hasDeparted(now)
            ? 'This trip has already departed and cannot be booked.'
            : 'This trip is full and cannot be booked.';
      });
      return;
    }

    setState(() => _submitting = true);
    try {
      final booking = await ref.read(shuttleApiProvider).createBooking(
            CreateBookingRequest(
              tripId: widget.trip.id,
              pilgrimName: _nameController.text,
              phone: _phoneController.text,
              seats: int.parse(_seatsController.text.trim()),
              idempotencyKey: _idempotencyKey,
            ),
          );
      ref.invalidate(tripsProvider);
      if (!mounted) return;
      setState(() {
        _success =
            'Booked ${booking.seats} seat(s). Booking id ${booking.id}.';
        _idempotencyKey = const Uuid().v4();
      });
    } on NetworkException {
      ref.invalidate(tripsProvider);
      if (!mounted) return;
      setState(() {
        _error = 'Could not reach the booking service. Please try again.';
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final trip = widget.trip;
    final canBook = trip.canBook(now);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Book seats',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                formatIstTime(trip.departureAt),
              ),
              Text(
                '${trip.remainingSeats} seats left',
                key: const Key('remaining-seats'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Pilgrim name',
                  border: OutlineInputBorder(),
                ),
                validator: validatePilgrimName,
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('phone-field'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
                validator: validatePhone,
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('seats-field'),
                controller: _seatsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of seats',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => validateSeats(value, trip.remainingSeats),
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('book-button'),
                onPressed: canBook && !_submitting ? _submit : null,
                child: Text(_submitting ? 'Booking…' : 'Book'),
              ),
              if (!canBook) ...[
                const SizedBox(height: 8),
                Text(
                  trip.hasDeparted(now)
                      ? 'This trip has already departed.'
                      : 'This trip is full.',
                  key: const Key('trip-unavailable'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  key: const Key('booking-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_success != null) ...[
                const SizedBox(height: 8),
                Text(
                  _success!,
                  key: const Key('booking-success'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
