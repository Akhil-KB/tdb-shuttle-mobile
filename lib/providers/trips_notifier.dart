import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdb_shuttle_mobile/models/trip.dart';
import 'package:tdb_shuttle_mobile/providers/providers.dart';

class TripQueryResult {
  const TripQueryResult({
    required this.routeId,
    required this.date,
    required this.trips,
    required this.generation,
  });

  final String routeId;
  final DateTime date;
  final List<Trip> trips;
  final int generation;
}

/// Loads trips for the current route and date.
///
/// Each load gets a generation number. If an older request finishes after a
/// newer selection, its result is dropped so the pilgrim never sees trips for
/// a route or date they have already left.
class TripsNotifier extends AsyncNotifier<TripQueryResult?> {
  int _generation = 0;

  @override
  Future<TripQueryResult?> build() async {
    final routeId = ref.watch(effectiveRouteIdProvider);
    final date = ref.watch(selectedDateProvider);
    final generation = ++_generation;
    if (routeId == null) {
      return null;
    }

    final trips = await ref.read(shuttleApiProvider).getTrips(routeId, date);
    if (generation != _generation) {
      return state.asData?.value;
    }
    final currentRoute = ref.read(effectiveRouteIdProvider);
    final currentDate = ref.read(selectedDateProvider);
    if (currentRoute != routeId || !_sameDay(currentDate, date)) {
      return state.asData?.value;
    }
    return TripQueryResult(
      routeId: routeId,
      date: date,
      trips: trips,
      generation: generation,
    );
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

final tripsProvider =
    AsyncNotifierProvider<TripsNotifier, TripQueryResult?>(TripsNotifier.new);
