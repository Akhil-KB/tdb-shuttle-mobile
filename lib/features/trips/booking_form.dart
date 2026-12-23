import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:tdb_shuttle_mobile/api/api_exception.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/models/create_booking_request.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/providers/trips_notifier.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';
import 'package:tdb_shuttle_mobile/validation/booking_validators.dart';
import 'package:tdb_shuttle_mobile/widgets/app_toast.dart';
import 'package:tdb_shuttle_mobile/widgets/phone_field.dart';
import 'package:tdb_shuttle_mobile/widgets/status_pill.dart';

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
      showAppToast(context, l10n.toastFormInvalid, tone: AppToastTone.error);
      return;
    }

    final now = ref.read(clockProvider)();
    if (!widget.trip.canBook(now)) {
      final message = widget.trip.hasDeparted(now)
          ? l10n.cannotBookDeparted
          : l10n.cannotBookFull;
      setState(() => _error = message);
      showAppToast(
        context,
        widget.trip.hasDeparted(now) ? l10n.toastDeparted : l10n.toastFull,
        tone: AppToastTone.error,
      );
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
      showAppToast(context, l10n.toastBooked, tone: AppToastTone.success);
      _resultFocus.requestFocus();
    } on NetworkException {
      ref.invalidate(tripsProvider);
      if (!mounted) return;
      setState(() {
        _error = l10n.bookingFailedNetwork;
      });
      showAppToast(context, l10n.bookingFailedNetwork, tone: AppToastTone.error);
      _resultFocus.requestFocus();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
      showAppToast(context, error.message, tone: AppToastTone.error);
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
    final scheme = Theme.of(context).colorScheme;
    final status = trip.hasDeparted(now)
        ? l10n.departed
        : trip.isFull
            ? l10n.full
            : l10n.seatsLeft(trip.remainingSeats);
    final tone = trip.hasDeparted(now)
        ? StatusTone.neutral
        : trip.isFull
            ? StatusTone.danger
            : trip.remainingSeats <= 5
                ? StatusTone.warning
                : StatusTone.positive;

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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.directions_bus, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        formatIstTimeLocalized(trip.departureAt, locale),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    StatusPill(
                      label: status,
                      tone: tone,
                      pillKey: const Key('remaining-seats'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.pilgrimName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  if (validatePilgrimName(value) == null) return null;
                  if (value == null || value.trim().isEmpty) {
                    return l10n.nameRequired;
                  }
                  return l10n.nameTooShort;
                },
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 12),
              PhoneField(
                fieldKey: const Key('phone-field'),
                controller: _phoneController,
                enabled: canBook && !_submitting,
              ),
              const SizedBox(height: 28),
              TextFormField(
                key: const Key('seats-field'),
                controller: _seatsController,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                decoration: InputDecoration(
                  labelText: l10n.seatCount,
                  prefixIcon: const Icon(Icons.event_seat_outlined),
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
                child: FilledButton.icon(
                  key: const Key('book-button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: canBook && !_submitting ? _submit : null,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(_submitting ? l10n.bookingInProgress : l10n.book),
                ),
              ),
              if (!canBook) ...[
                const SizedBox(height: 12),
                _Banner(
                  message: trip.hasDeparted(now) ? l10n.tripDeparted : l10n.tripFull,
                  tone: StatusTone.neutral,
                  bannerKey: const Key('trip-unavailable'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  focused: true,
                  child: Focus(
                    focusNode: _resultFocus,
                    child: _Banner(
                      message: _error!,
                      tone: StatusTone.danger,
                      bannerKey: const Key('booking-error'),
                    ),
                  ),
                ),
              ],
              if (_success != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  focused: true,
                  child: Focus(
                    focusNode: _resultFocus,
                    child: _Banner(
                      message: _success!,
                      tone: StatusTone.positive,
                      bannerKey: const Key('booking-success'),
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

class _Banner extends StatelessWidget {
  const _Banner({
    required this.message,
    required this.tone,
    required this.bannerKey,
  });

  final String message;
  final StatusTone tone;
  final Key bannerKey;

  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      StatusTone.positive => (
          background: const Color(0xFFE5F4EA),
          foreground: const Color(0xFF1B6B3A),
        ),
      StatusTone.warning => (
          background: const Color(0xFFFFF1D6),
          foreground: const Color(0xFF8A5A00),
        ),
      StatusTone.danger => (
          background: const Color(0xFFF8E4E8),
          foreground: const Color(0xFF8B1E3F),
        ),
      StatusTone.neutral => (
          background: const Color(0xFFECE7E4),
          foreground: const Color(0xFF5C4A4E),
        ),
    };

    return Container(
      key: bannerKey,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: colors.foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
