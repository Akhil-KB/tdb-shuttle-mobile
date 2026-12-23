import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/features/trips/booking_form.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/l10n/route_labels.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';
import 'package:tdb_shuttle_mobile/providers/trips_notifier.dart';
import 'package:tdb_shuttle_mobile/routing/app_router.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';
import 'package:tdb_shuttle_mobile/widgets/app_toast.dart';
import 'package:tdb_shuttle_mobile/widgets/empty_state.dart';
import 'package:tdb_shuttle_mobile/widgets/status_pill.dart';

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
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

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
          titleSpacing: 12,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(l10n.appTitle),
          ),
          actions: [
            Semantics(
              button: true,
              label: l10n.language,
              child: PopupMenuButton<String>(
                key: const Key('language-menu'),
                tooltip: l10n.language,
                onSelected: (code) {
                  ref.read(localeProvider.notifier).setLocale(Locale(code));
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'en', child: Text(l10n.english)),
                  PopupMenuItem(value: 'ml', child: Text(l10n.malayalam)),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: Text(
                      locale.languageCode == 'ml' ? 'മലയാളം' : 'EN',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            TextButton(
              key: const Key('my-bookings'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () => context.push('/bookings'),
              child: Text(l10n.myBookings),
            ),
          ],
        ),
        body: routesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(key: Key('routes-loading')),
          ),
          error: (error, _) => _ErrorPane(
            message: l10n.routesLoadError,
            onRetry: () => ref.invalidate(routesProvider),
          ),
          data: (routes) {
            if (routes.isEmpty) {
              return EmptyState(
                icon: Icons.alt_route,
                message: l10n.noRoutes,
                messageKey: const Key('routes-empty'),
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
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.appSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Semantics(
            label: l10n.routeSemantics,
            child: DropdownButtonFormField<String>(
              key: Key('route-dropdown-$selectedRouteId'),
              initialValue: selectedRouteId,
              decoration: InputDecoration(
                labelText: l10n.routeLabel,
                prefixIcon: const Icon(Icons.directions_bus_outlined),
              ),
              items: [
                for (final route in routes)
                  DropdownMenuItem(
                    value: route.id,
                    child: Text(localizedRouteLabel(l10n, route)),
                  ),
              ],
              onChanged: onRouteChanged,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              for (var index = 0; index < 7; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                Builder(
                  builder: (context) {
                    final date = today.add(Duration(days: index));
                    final selected = date.year == selectedDate.year &&
                        date.month == selectedDate.month &&
                        date.day == selectedDate.day;
                    final label = formatIstDateLocalized(date, locale);
                    final chipLabel =
                        index == 0 ? '${l10n.today} · $label' : label;
                    return Semantics(
                      button: true,
                      selected: selected,
                      label: l10n.dateSemantics(label),
                      child: ChoiceChip(
                        key: Key('date-${formatIstDate(date)}'),
                        label: Text(chipLabel),
                        selected: selected,
                        onSelected: (_) => onDateChanged(date),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: tripsAsync.when(
            skipLoadingOnReload: true,
            loading: () => const Center(
              child: CircularProgressIndicator(key: Key('trips-loading')),
            ),
            error: (error, _) => _ErrorPane(
              message: l10n.tripsLoadError,
              onRetry: () => ref.read(tripsProvider.notifier).reload(),
            ),
            data: (result) {
              if (selectedRouteId == null) {
                return EmptyState(
                  icon: Icons.route,
                  message: l10n.pickRoute,
                  messageKey: const Key('trips-need-route'),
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
                return EmptyState(
                  icon: Icons.event_busy,
                  message: l10n.noTrips,
                  messageKey: const Key('trips-empty'),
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
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('change-trip'),
                        onPressed: () => ref
                            .read(selectedTripIdProvider.notifier)
                            .select(null),
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.changeTrip),
                      ),
                    ),
                    BookingForm(trip: selectedTrip),
                  ],
                );
              }
              return ListView.separated(
                key: Key(
                  'trips-for-$selectedRouteId-${formatIstDate(selectedDate)}',
                ),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: trips.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final trip = trips[index];
                  return _TripTile(
                    trip: trip,
                    now: now,
                    selected: trip.id == selectedTripId,
                    onTap: () {
                      if (trip.hasDeparted(now)) {
                        showAppToast(
                          context,
                          l10n.toastDeparted,
                          tone: AppToastTone.info,
                        );
                      } else if (trip.isFull) {
                        showAppToast(
                          context,
                          l10n.toastFull,
                          tone: AppToastTone.info,
                        );
                      }
                      ref.read(selectedTripIdProvider.notifier).select(trip.id);
                    },
                  );
                },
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
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final departed = trip.hasDeparted(now);
    final status = departed
        ? l10n.departed
        : trip.isFull
            ? l10n.full
            : l10n.seatsLeft(trip.remainingSeats);
    final time = formatIstTimeLocalized(trip.departureAt, locale);
    final tone = departed
        ? StatusTone.neutral
        : trip.isFull
            ? StatusTone.danger
            : trip.remainingSeats <= 5
                ? StatusTone.warning
                : StatusTone.positive;
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: l10n.tripSemantics(time, status),
      child: Card(
        color: selected ? scheme.primary.withValues(alpha: 0.06) : null,
        child: InkWell(
          key: Key('trip-${trip.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.schedule,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      StatusPill(
                        label: status,
                        tone: tone,
                        pillKey: Key('trip-status-${trip.id}'),
                      ),
                    ],
                  ),
                ),
                Icon(
                  departed || trip.isFull
                      ? Icons.block
                      : Icons.chevron_right,
                  color: departed || trip.isFull
                      ? scheme.outline
                      : scheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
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
            Icon(
              Icons.wifi_off_rounded,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              key: const Key('error-message'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('retry-button'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}
