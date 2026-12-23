import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/providers/trips_notifier.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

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
  final _resultFocus = FocusNode();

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
    _resultFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final l10n = AppLocalizations.of(context);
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
            ? l10n.cannotBookDeparted
            : l10n.cannotBookFull;
      });
      _resultFocus.requestFocus();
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
        _success = l10n.bookingSuccess(booking.seats, booking.id);
        _idempotencyKey = const Uuid().v4();
      });
      _resultFocus.requestFocus();
    } on NetworkException {
      ref.invalidate(tripsProvider);
      if (!mounted) return;
      setState(() {
        _error = l10n.bookingFailedNetwork;
      });
      _resultFocus.requestFocus();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
      _resultFocus.requestFocus();
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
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
                l10n.bookSeats,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(formatIstTimeLocalized(trip.departureAt, locale)),
              Text(
                l10n.seatsLeft(trip.remainingSeats),
                key: const Key('remaining-seats'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.pilgrimName,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.nameRequired;
                  }
                  if (value.trim().length < 2) {
                    return l10n.nameTooShort;
                  }
                  return null;
                },
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('phone-field'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                    return l10n.phoneInvalid;
                  }
                  return null;
                },
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('seats-field'),
                controller: _seatsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.seatCount,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final seats = int.tryParse(value?.trim() ?? '');
                  if (seats == null || seats < 1) {
                    return l10n.seatsRequired;
                  }
                  if (seats > trip.remainingSeats) {
                    return l10n.seatsTooMany(trip.remainingSeats);
                  }
                  return null;
                },
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: l10n.book,
                child: FilledButton(
                  key: const Key('book-button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: canBook && !_submitting ? _submit : null,
                  child: Text(_submitting ? l10n.bookingInProgress : l10n.book),
                ),
              ),
              if (!canBook) ...[
                const SizedBox(height: 8),
                Text(
                  trip.hasDeparted(now) ? l10n.tripDeparted : l10n.tripFull,
                  key: const Key('trip-unavailable'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  focused: true,
                  child: Focus(
                    focusNode: _resultFocus,
                    child: Text(
                      _error!,
                      key: const Key('booking-error'),
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                ),
              ],
              if (_success != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  focused: true,
                  child: Focus(
                    focusNode: _resultFocus,
                    child: Text(
                      _success!,
                      key: const Key('booking-success'),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
