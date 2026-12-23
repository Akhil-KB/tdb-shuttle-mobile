import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/models/shuttle_route.dart';

String localizedPlaceName(AppLocalizations l10n, String englishName) {
  return switch (englishName) {
    'Nilakkal' => l10n.placeNilakkal,
    'Pamba' => l10n.placePamba,
    'Erumely' => l10n.placeErumely,
    _ => englishName,
  };
}

String localizedRouteLabel(AppLocalizations l10n, ShuttleRoute route) {
  return l10n.routeName(
    localizedPlaceName(l10n, route.origin),
    localizedPlaceName(l10n, route.destination),
  );
}
