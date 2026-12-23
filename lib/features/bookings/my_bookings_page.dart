import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/providers/bookings_notifier.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    await ref.read(bookingsProvider.notifier).load(_phoneController.text);
  }

  Future<void> _confirmCancel(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.cancelConfirmTitle),
          content: Text(
            l10n.cancelConfirmBody(
              booking.seats,
              formatIstDateTimeLocalized(booking.departureAt, locale),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.keepBooking),
            ),
            FilledButton(
              key: const Key('confirm-cancel'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.cancelBooking),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await ref.read(bookingsProvider.notifier).cancel(booking.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(bookingsProvider);
    final routes =
        ref.watch(routesProvider).asData?.value ?? const <ShuttleRoute>[];
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myBookings)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('bookings-phone-field'),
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
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: l10n.findBookings,
                    child: FilledButton(
                      key: const Key('find-bookings'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: state.loading ? null : _search,
                      child: Text(l10n.findBookings),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (state.loading)
              const CircularProgressIndicator(key: Key('bookings-loading')),
            if (state.error != null)
              Text(l10n.bookingsLoadError, key: const Key('bookings-error')),
            if (state.cancelError != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  state.cancelError == 'departed'
                      ? l10n.cannotCancelDeparted
                      : state.cancelError == 'cancel_failed'
                          ? l10n.cancelFailed
                          : state.cancelError!,
                  key: const Key('cancel-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: state.bookings.isEmpty &&
                      !state.loading &&
                      state.phone.isNotEmpty
                  ? Center(
                      child: Text(
                        l10n.noBookings,
                        key: const Key('bookings-empty'),
                      ),
                    )
                  : ListView.builder(
                      itemCount: state.bookings.length,
                      itemBuilder: (context, index) {
                        final booking = state.bookings[index];
                        return _BookingCard(
                          booking: booking,
                          routeLabel: _routeLabel(routes, booking.routeId),
                          now: now,
                          onCancel: () => _confirmCancel(booking),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _routeLabel(List<ShuttleRoute> routes, String routeId) {
    for (final route in routes) {
      if (route.id == routeId) return route.label;
    }
    return routeId;
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.routeLabel,
    required this.now,
    required this.onCancel,
  });

  final Booking booking;
  final String routeLabel;
  final DateTime now;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final departed = booking.hasDeparted(now);
    final canCancel = !booking.isCancelled && !departed;

    return Card(
      key: Key('booking-${booking.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(routeLabel, style: Theme.of(context).textTheme.titleMedium),
            Text(formatIstDateLocalized(booking.departureAt, locale)),
            Text(formatIstTimeLocalized(booking.departureAt, locale)),
            Text('${booking.seats} ${l10n.seatWord}'),
            Text(
              booking.isCancelled ? l10n.statusCancelled : l10n.statusConfirmed,
              key: Key('booking-status-${booking.id}'),
            ),
            if (departed && !booking.isCancelled)
              Text(
                l10n.cannotCancelDeparted,
                key: const Key('departed-cancel-reason'),
              ),
            if (canCancel)
              Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  button: true,
                  label: l10n.cancel,
                  child: TextButton(
                    key: Key('cancel-${booking.id}'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onCancel,
                    child: Text(l10n.cancel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
