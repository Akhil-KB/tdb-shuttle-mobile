import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/features/trips/booking_form.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

class TripListPage extends ConsumerWidget {
  const TripListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routesAsync = ref.watch(routesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('TDB Shuttle')),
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
              child: Text('No routes are available.', key: Key('routes-empty')),
            );
          }
          return _TripSearchBody(routes: routes);
        },
      ),
    );
  }
}

class _TripSearchBody extends ConsumerWidget {
  const _TripSearchBody({required this.routes});

  final List<ShuttleRoute> routes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRouteId = ref.watch(selectedRouteIdProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedTripId = ref.watch(selectedTripIdProvider);
    final tripsAsync = ref.watch(tripsProvider);
    final now = ref.watch(clockProvider)();
    final today = istCalendarDate(now);

    if (selectedRouteId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedRouteIdProvider.notifier).select(routes.first.id);
      });
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: DropdownButtonFormField<String>(
            key: const Key('route-dropdown'),
            initialValue: selectedRouteId ?? routes.first.id,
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
            onChanged: (value) {
              ref.read(selectedRouteIdProvider.notifier).select(value);
              ref.read(selectedTripIdProvider.notifier).select(null);
            },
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
                onSelected: (_) {
                  ref.read(selectedDateProvider.notifier).select(date);
                  ref.read(selectedTripIdProvider.notifier).select(null);
                },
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
              onRetry: () => ref.invalidate(tripsProvider),
            ),
            data: (trips) {
              if (selectedRouteId == null) {
                return const Center(
                  child: Text(
                    'Pick a route to see trips.',
                    key: Key('trips-need-route'),
                  ),
                );
              }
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
            Text(message, key: const Key('error-message'), textAlign: TextAlign.center),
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
