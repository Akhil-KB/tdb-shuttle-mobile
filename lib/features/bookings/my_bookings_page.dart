import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/l10n/route_labels.dart';
import 'package:tdb_shuttle_mobile/models/booking.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/providers/bookings_notifier.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';
import 'package:tdb_shuttle_mobile/widgets/app_toast.dart';
import 'package:tdb_shuttle_mobile/widgets/empty_state.dart';
import 'package:tdb_shuttle_mobile/widgets/phone_field.dart';
import 'package:tdb_shuttle_mobile/widgets/status_pill.dart';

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
      showAppToast(
        context,
        AppLocalizations.of(context).toastFormInvalid,
        tone: AppToastTone.error,
      );
      return;
    }
    await ref.read(bookingsProvider.notifier).load(_phoneController.text);
    if (!mounted) return;
    final state = ref.read(bookingsProvider);
    if (state.error != null) {
      showAppToast(
        context,
        AppLocalizations.of(context).bookingsLoadError,
        tone: AppToastTone.error,
      );
    }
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
      if (!mounted) return;
      final state = ref.read(bookingsProvider);
      if (state.cancelError == null) {
        showAppToast(context, l10n.toastCancelled, tone: AppToastTone.success);
      } else {
        final message = state.cancelError == 'departed'
            ? l10n.cannotCancelDeparted
            : state.cancelError == 'cancel_failed'
                ? l10n.cancelFailed
                : state.cancelError!;
        showAppToast(context, message, tone: AppToastTone.error);
      }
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.searchBookingsHint,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      PhoneField(
                        fieldKey: const Key('bookings-phone-field'),
                        controller: _phoneController,
                      ),
                      const SizedBox(height: 28),
                      Semantics(
                        button: true,
                        label: l10n.findBookings,
                        child: FilledButton.icon(
                          key: const Key('find-bookings'),
                          onPressed: state.loading ? null : _search,
                          icon: const Icon(Icons.search),
                          label: Text(l10n.findBookings),
                        ),
                      ),
                    ],
                  ),
                ),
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
                  ? EmptyState(
                      icon: Icons.inbox_outlined,
                      message: l10n.noBookings,
                      messageKey: const Key('bookings-empty'),
                    )
                  : ListView.separated(
                          itemCount: state.bookings.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final booking = state.bookings[index];
                            return _BookingCard(
                              booking: booking,
                              routeLabel: _routeLabel(l10n, routes, booking.routeId),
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

  String _routeLabel(
    AppLocalizations l10n,
    List<ShuttleRoute> routes,
    String routeId,
  ) {
    for (final route in routes) {
      if (route.id == routeId) return localizedRouteLabel(l10n, route);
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
    final status =
        booking.isCancelled ? l10n.statusCancelled : l10n.statusConfirmed;

    return Card(
      key: Key('booking-${booking.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    routeLabel,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                StatusPill(
                  label: status,
                  tone: booking.isCancelled
                      ? StatusTone.neutral
                      : StatusTone.positive,
                  pillKey: Key('booking-status-${booking.id}'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(booking.pilgrimName),
            Text(formatIstDateLocalized(booking.departureAt, locale)),
            Text(formatIstTimeLocalized(booking.departureAt, locale)),
            Text('${booking.seats} ${l10n.seatWord}'),
            Text('${l10n.bookingIdLabel}: ${booking.id}'),
            if (departed && !booking.isCancelled)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.cannotCancelDeparted,
                  key: const Key('departed-cancel-reason'),
                ),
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
