import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/providers/bookings_notifier.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';
import 'package:tdb_shuttle_mobile/validation/booking_validators.dart';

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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel booking?'),
          content: Text(
            'Cancel ${booking.seats} seat(s) on ${formatIstDateTime(booking.departureAt)}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep booking'),
            ),
            FilledButton(
              key: const Key('confirm-cancel'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cancel booking'),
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
    final state = ref.watch(bookingsProvider);
    final routes = ref.watch(routesProvider).asData?.value ?? const <ShuttleRoute>[];
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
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
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        border: OutlineInputBorder(),
                      ),
                      validator: validatePhone,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('find-bookings'),
                    onPressed: state.loading ? null : _search,
                    child: const Text('Find'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (state.loading)
              const CircularProgressIndicator(key: Key('bookings-loading')),
            if (state.error != null)
              Text(state.error!, key: const Key('bookings-error')),
            if (state.cancelError != null)
              Text(
                state.cancelError!,
                key: const Key('cancel-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            Expanded(
              child: state.bookings.isEmpty && !state.loading && state.phone.isNotEmpty
                  ? const Center(
                      child: Text(
                        'No bookings for this phone number.',
                        key: Key('bookings-empty'),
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
            Text(formatIstDate(booking.departureAt)),
            Text(formatIstTime(booking.departureAt)),
            Text('${booking.seats} seat(s)'),
            Text(
              booking.isCancelled ? 'Cancelled' : 'Confirmed',
              key: Key('booking-status-${booking.id}'),
            ),
            if (departed && !booking.isCancelled)
              const Text(
                'This trip has already departed, so the booking cannot be cancelled.',
                key: Key('departed-cancel-reason'),
              ),
            if (canCancel)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: Key('cancel-${booking.id}'),
                  onPressed: onCancel,
                  child: const Text('Cancel'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
