import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/storage/selection_store.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class IncomingSelection {
  const IncomingSelection({this.routeId, this.date});

  final String? routeId;
  final DateTime? date;
}

/// Deep-link selection applied before the first frame, so the first trip
/// request already uses the linked route and date.
final incomingSelectionProvider = Provider<IncomingSelection>(
  (ref) => const IncomingSelection(),
);

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences must be overridden at startup');
});

final selectionStoreProvider = Provider<SelectionStore>((ref) {
  return SelectionStore(ref.watch(sharedPreferencesProvider));
});

final shuttleApiProvider = Provider<ShuttleApi>((ref) {
  return MockShuttleApi(clock: ref.watch(clockProvider));
});

final routesProvider = FutureProvider<List<ShuttleRoute>>((ref) {
  return ref.watch(shuttleApiProvider).getRoutes();
});

class SelectedRouteId extends Notifier<String?> {
  @override
  String? build() {
    return ref.watch(incomingSelectionProvider).routeId ??
        ref.watch(selectionStoreProvider).read().routeId;
  }

  void select(String? routeId) => state = routeId;
}

final selectedRouteIdProvider =
    NotifierProvider<SelectedRouteId, String?>(SelectedRouteId.new);

class SelectedDate extends Notifier<DateTime> {
  @override
  DateTime build() {
    final incoming = ref.watch(incomingSelectionProvider).date;
    final saved = ref.watch(selectionStoreProvider).read().date;
    return incoming ?? saved ?? istCalendarDate(ref.watch(clockProvider)());
  }

  void select(DateTime date) {
    state = DateTime(date.year, date.month, date.day);
  }
}

final selectedDateProvider =
    NotifierProvider<SelectedDate, DateTime>(SelectedDate.new);

class SelectedTripId extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? tripId) => state = tripId;
}

final selectedTripIdProvider =
    NotifierProvider<SelectedTripId, String?>(SelectedTripId.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final code = ref.watch(selectionStoreProvider).readLocaleCode();
    if (code == 'ml') {
      return const Locale('ml');
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref.read(selectionStoreProvider).saveLocaleCode(locale.languageCode);
  }
}

final localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Selected route, or the first loaded route when the pilgrim has not chosen yet.
final effectiveRouteIdProvider = Provider<String?>((ref) {
  final selected = ref.watch(selectedRouteIdProvider);
  if (selected != null) {
    return selected;
  }
  final routes = ref.watch(routesProvider).asData?.value;
  if (routes == null || routes.isEmpty) {
    return null;
  }
  return routes.first.id;
});
