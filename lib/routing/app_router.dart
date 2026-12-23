import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/features/bookings/my_bookings_page.dart';
import 'package:tdb_shuttle_mobile/features/trips/trip_list_page.dart';

GoRouter createRouter({String initialLocation = '/trips'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) {
          final query = state.uri.query;
          return query.isEmpty ? '/trips' : '/trips?$query';
        },
      ),
      GoRoute(
        path: '/trips',
        builder: (context, state) {
          return TripListPage(
            routeId: state.uri.queryParameters['route'],
            date: state.uri.queryParameters['date'],
          );
        },
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, state) => const MyBookingsPage(),
      ),
    ],
    errorBuilder: (context, state) {
      final uri = state.uri;
      // tdbshuttle://trips?... can arrive with host "trips" and an empty path.
      if (uri.host == 'trips' || uri.path == '/trips' || uri.path == 'trips') {
        return TripListPage(
          routeId: uri.queryParameters['route'],
          date: uri.queryParameters['date'],
        );
      }
      return Scaffold(
        body: Center(child: Text('No route for ${state.uri}')),
      );
    },
  );
}

String tripsLocation({String? routeId, DateTime? date}) {
  final params = <String, String>{};
  if (routeId != null && routeId.isNotEmpty) {
    params['route'] = routeId;
  }
  if (date != null) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    params['date'] = '${date.year}-$month-$day';
  }
  return Uri(path: '/trips', queryParameters: params.isEmpty ? null : params)
      .toString();
}

DateTime? parseIsoDate(String? raw) {
  if (raw == null) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}
