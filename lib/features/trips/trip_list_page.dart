import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/features/trips/booking_form.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/providers/trips_notifier.dart';
import 'package:tdb_shuttle_mobile/routing/app_router.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

class TripListPage extends ConsumerStatefulWidget {
  const TripListPage({super.key, this.routeId, this.date});

  final String? routeId;
  final String? date;

  @override
  ConsumerState<TripListPage> createState() => _TripListPageState();
}

class _TripListPageState extends ConsumerState<TripListPage> {
  @override
  void didUpdateWidget(covariant TripListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeId != widget.routeId || oldWidget.date != widget.date) {
      Future<void>.microtask(_applyIncomingSelection);
    }
  }

  void _applyIncomingSelection() {
    if (!mounted) return;
    final routeId = widget.routeId;
    final date = parseIsoDate(widget.date);
    if (routeId != null && routeId.isNotEmpty) {
      ref.read(selectedRouteIdProvider.notifier).select(routeId);
    }
    if (date != null) {
      ref.read(selectedDateProvider.notifier).select(date);
    }
    _persist();
  }

  Future<void> _persist() {
    return ref.read(selectionStoreProvider).save(
          routeId: ref.read(effectiveRouteIdProvider),
          date: ref.read(selectedDateProvider),
        );
  }

  Future<void> _goToSelection({
    required String? routeId,
    required DateTime date,
    required bool push,
  }) async {
    ref.read(selectedRouteIdProvider.notifier).select(routeId);
    ref.read(selectedDateProvider.notifier).select(date);
    ref.read(selectedTripIdProvider.notifier).select(null);
    await _persist();
    if (!mounted) return;
    final location = tripsLocation(routeId: routeId, date: date);
    if (push) {
      context.push(location);
    } else {
      context.go(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routesAsync = ref.watch(routesProvider);
    final selectedTripId = ref.watch(selectedTripIdProvider);

    return PopScope(
      canPop: selectedTripId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (ref.read(selectedTripIdProvider) != null) {
          ref.read(selectedTripIdProvider.notifier).select(null);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TDB Shuttle'),
          actions: [
            TextButton(
              key: const Key('my-bookings'),
              onPressed: () => context.push('/bookings'),
              child: const Text('My bookings'),
            ),
          ],
        ),
        body: routesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(key: Key('routes-loading')),
          ),
          error: (error, _) => _ErrorPane(
            message: 'Could not load routes. Please try again.',
            onRetry: () => ref.invalidate(routesProvider),
          ),
          data: (routes) {
            if (routes.isEmpty) {
              return const Center(
                child:
                    Text('No routes are available.', key: Key('routes-empty')),
              );
            }
            return _TripSearchBody(
              routes: routes,
              onRouteChanged: (routeId) {
                _goToSelection(
                  routeId: routeId,
                  date: ref.read(selectedDateProvider),
                  push: true,
                );
              },
              onDateChanged: (date) {
                _goToSelection(
                  routeId: ref.read(effectiveRouteIdProvider),
                  date: date,
                  push: true,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TripSearchBody extends ConsumerWidget {
  const _TripSearchBody({
    required this.routes,
    required this.onRouteChanged,
    required this.onDateChanged,
  });

  final List<ShuttleRoute> routes;
  final ValueChanged<String?> onRouteChanged;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRouteId = ref.watch(effectiveRouteIdProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedTripId = ref.watch(selectedTripIdProvider);
    final tripsAsync = ref.watch(tripsProvider);
    final now = ref.watch(clockProvider)();
    final today = istCalendarDate(now);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: DropdownButtonFormField<String>(
            key: Key('route-dropdown-$selectedRouteId'),
            initialValue: selectedRouteId,
            decoration: const InputDecoration(
              labelText: 'Route',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final route in routes)
                DropdownMenuItem(
                  value: route.id,
                  child: Text(route.label),
                ),
            ],
            onChanged: onRouteChanged,
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final date = today.add(Duration(days: index));
              final selected = date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;
              return ChoiceChip(
                key: Key('date-${formatIstDate(date)}'),
                label: Text(formatIstDate(date)),
                selected: selected,
                onSelected: (_) => onDateChanged(date),
              );
            },
          ),
        ),
        Expanded(
          child: tripsAsync.when(
            skipLoadingOnReload: true,
            loading: () => const Center(
              child: CircularProgressIndicator(key: Key('trips-loading')),
            ),
            error: (error, _) => _ErrorPane(
              message: 'Could not load trips. Please try again.',
              onRetry: () => ref.read(tripsProvider.notifier).reload(),
            ),
            data: (result) {
              if (selectedRouteId == null) {
                return const Center(
                  child: Text(
                    'Pick a route to see trips.',
                    key: Key('trips-need-route'),
                  ),
                );
              }
              if (result == null ||
                  result.routeId != selectedRouteId ||
                  result.date.year != selectedDate.year ||
                  result.date.month != selectedDate.month ||
                  result.date.day != selectedDate.day) {
                return const Center(
                  child: CircularProgressIndicator(key: Key('trips-loading')),
                );
              }
              final trips = result.trips;
              if (trips.isEmpty) {
                return const Center(
                  child: Text(
                    'No trips on this date.',
                    key: Key('trips-empty'),
                  ),
                );
              }
              Trip? selectedTrip;
              for (final trip in trips) {
                if (trip.id == selectedTripId) {
                  selectedTrip = trip;
                  break;
                }
              }
              if (selectedTrip != null) {
                return ListView(
                  key: Key(
                    'trips-for-$selectedRouteId-${formatIstDate(selectedDate)}',
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('change-trip'),
                        onPressed: () => ref
                            .read(selectedTripIdProvider.notifier)
                            .select(null),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Change trip'),
                      ),
                    ),
                    BookingForm(trip: selectedTrip),
                  ],
                );
              }
              return ListView(
                key: Key(
                  'trips-for-$selectedRouteId-${formatIstDate(selectedDate)}',
                ),
                children: [
                  for (final trip in trips)
                    _TripTile(
                      trip: trip,
                      now: now,
                      selected: trip.id == selectedTripId,
                      onTap: () => ref
                          .read(selectedTripIdProvider.notifier)
                          .select(trip.id),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({
    required this.trip,
    required this.now,
    required this.selected,
    required this.onTap,
  });

  final Trip trip;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final departed = trip.hasDeparted(now);
    final status = departed
        ? 'Departed'
        : trip.isFull
            ? 'Full'
            : '${trip.remainingSeats} seats left';

    return ListTile(
      key: Key('trip-${trip.id}'),
      selected: selected,
      title: Text(formatIstTime(trip.departureAt)),
      subtitle: Text(status, key: Key('trip-status-${trip.id}')),
      trailing: departed || trip.isFull
          ? const Icon(Icons.block)
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _ErrorPane extends StatelessWidget {
  const _ErrorPane({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              key: const Key('error-message'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('retry-button'),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
