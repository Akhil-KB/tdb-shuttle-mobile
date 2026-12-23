import 'package:shared_preferences/shared_preferences.dart';

class SavedSelection {
  const SavedSelection({this.routeId, this.date});

  final String? routeId;
  final DateTime? date;
}

class SelectionStore {
  SelectionStore(this._prefs);

  static const _routeKey = 'selected_route_id';
  static const _dateKey = 'selected_date';
  static const _localeKey = 'selected_locale';

  final SharedPreferences _prefs;

  SavedSelection read() {
    final routeId = _prefs.getString(_routeKey);
    final rawDate = _prefs.getString(_dateKey);
    DateTime? date;
    if (rawDate != null) {
      final parts = rawDate.split('-');
      if (parts.length == 3) {
        final year = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final day = int.tryParse(parts[2]);
        if (year != null && month != null && day != null) {
          date = DateTime(year, month, day);
        }
      }
    }
    return SavedSelection(routeId: routeId, date: date);
  }

  String? readLocaleCode() => _prefs.getString(_localeKey);

  Future<void> saveLocaleCode(String code) => _prefs.setString(_localeKey, code);

  Future<void> save({required String? routeId, required DateTime date}) async {
    if (routeId == null) {
      await _prefs.remove(_routeKey);
    } else {
      await _prefs.setString(_routeKey, routeId);
    }
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    await _prefs.setString(_dateKey, '${date.year}-$month-$day');
  }
}
