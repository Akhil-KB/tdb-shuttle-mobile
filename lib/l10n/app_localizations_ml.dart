// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'ടി.ഡി.ബി. ഷട്ടിൽ';

  @override
  String get appSubtitle => 'തീർത്ഥാടക ഷട്ടിൽ ബുക്കിങ്';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get available => 'ലഭ്യം';

  @override
  String get searchBookingsHint => 'ബുക്കിങ്ങിന് ഉപയോഗിച്ച ഫോൺ നമ്പർ നൽകുക.';

  @override
  String get bookingIdLabel => 'ബുക്കിങ് നമ്പർ';

  @override
  String get routeLabel => 'റൂട്ട്';

  @override
  String routeName(String origin, String destination) {
    return '$origin – $destination';
  }

  @override
  String get placeNilakkal => 'നിലയ്ക്കൽ';

  @override
  String get placePamba => 'പമ്പ';

  @override
  String get placeErumely => 'എരുമേലി';

  @override
  String get routeSemantics => 'ഷട്ടിൽ റൂട്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String dateSemantics(String date) {
    return 'യാത്രാ തീയതി $date';
  }

  @override
  String tripSemantics(String time, String status) {
    return '$time യാത്ര, $status';
  }

  @override
  String seatsLeft(int count) {
    return '$count സീറ്റുകൾ ബാക്കി';
  }

  @override
  String get departed => 'പുറപ്പെട്ടു';

  @override
  String get full => 'നിറഞ്ഞു';

  @override
  String get changeTrip => 'യാത്ര മാറ്റുക';

  @override
  String get bookSeats => 'സീറ്റുകൾ ബുക്ക് ചെയ്യുക';

  @override
  String get pilgrimName => 'തീർത്ഥാടകന്റെ പേര്';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get seatCount => 'സീറ്റുകളുടെ എണ്ണം';

  @override
  String get book => 'ബുക്ക് ചെയ്യുക';

  @override
  String get bookingInProgress => 'ബുക്ക് ചെയ്യുന്നു…';

  @override
  String get tripDeparted => 'ഈ യാത്ര ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String get tripFull => 'ഈ യാത്ര നിറഞ്ഞു.';

  @override
  String get cannotBookDeparted =>
      'ഈ യാത്ര ഇതിനകം പുറപ്പെട്ടതിനാൽ ബുക്ക് ചെയ്യാനാവില്ല.';

  @override
  String get cannotBookFull => 'ഈ യാത്ര നിറഞ്ഞതിനാൽ ബുക്ക് ചെയ്യാനാവില്ല.';

  @override
  String get bookingFailedNetwork =>
      'ബുക്കിങ് സേവനവുമായി ബന്ധപ്പെടാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String bookingSuccess(int seats, String id) {
    return '$seats സീറ്റ് ബുക്ക് ചെയ്തു. ബുക്കിങ് നമ്പർ $id.';
  }

  @override
  String get routesLoadError =>
      'റൂട്ടുകൾ ലഭ്യമാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get tripsLoadError => 'യാത്രകൾ ലഭ്യമാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get noRoutes => 'റൂട്ടുകൾ ലഭ്യമല്ല.';

  @override
  String get noTrips => 'ഈ തീയതിയിൽ യാത്രകളില്ല.';

  @override
  String get pickRoute => 'യാത്രകൾ കാണാൻ ഒരു റൂട്ട് തിരഞ്ഞെടുക്കുക.';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get myBookings => 'എന്റെ ബുക്കിങ്ങുകൾ';

  @override
  String get findBookings => 'കണ്ടെത്തുക';

  @override
  String get noBookings => 'ഈ ഫോൺ നമ്പറിൽ ബുക്കിങ്ങുകളില്ല.';

  @override
  String get bookingsLoadError =>
      'ബുക്കിങ്ങുകൾ ലഭ്യമാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get cancelBooking => 'ബുക്കിങ് റദ്ദാക്കുക';

  @override
  String get keepBooking => 'ബുക്കിങ് നിലനിർത്തുക';

  @override
  String get cancelConfirmTitle => 'ബുക്കിങ് റദ്ദാക്കണോ?';

  @override
  String cancelConfirmBody(int seats, String when) {
    return '$when ലെ $seats സീറ്റ് റദ്ദാക്കണോ?';
  }

  @override
  String get statusConfirmed => 'സ്ഥിരീകരിച്ചു';

  @override
  String get statusCancelled => 'റദ്ദാക്കി';

  @override
  String get cannotCancelDeparted =>
      'ഈ യാത്ര ഇതിനകം പുറപ്പെട്ടതിനാൽ ബുക്കിങ് റദ്ദാക്കാനാവില്ല.';

  @override
  String get cancelFailed =>
      'റദ്ദാക്കൽ പരാജയപ്പെട്ടു. ബുക്കിങ് ഇപ്പോഴും സജീവമാണ്.';

  @override
  String get language => 'ഭാഷ';

  @override
  String get english => 'English';

  @override
  String get malayalam => 'മലയാളം';

  @override
  String get nameRequired => 'തീർത്ഥാടകന്റെ പേര് നൽകുക';

  @override
  String get nameTooShort => 'പേരിന് കുറഞ്ഞത് 2 അക്ഷരം വേണം';

  @override
  String get phoneRequired => 'ഫോൺ നമ്പർ നൽകുക';

  @override
  String get phoneDigits => 'ഫോൺ നമ്പർ 10 അക്കമായിരിക്കണം';

  @override
  String get phoneInvalid => '10 അക്ക ഇന്ത്യൻ മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get phoneHelper => 'കൃത്യം 10 അക്കം നൽകുക';

  @override
  String get toastBooked => 'സീറ്റുകൾ ബുക്ക് ചെയ്തു.';

  @override
  String get toastCancelled => 'ബുക്കിങ് റദ്ദാക്കി.';

  @override
  String get toastDeparted => 'ഈ യാത്ര ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String get toastFull => 'ഈ യാത്ര നിറഞ്ഞു.';

  @override
  String get toastFormInvalid => 'അടയാളപ്പെടുത്തിയ ഫീൽഡുകൾ തിരുത്തുക.';

  @override
  String get seatsRequired => 'സീറ്റുകളുടെ എണ്ണം നൽകുക';

  @override
  String seatsTooMany(int count) {
    return 'ഈ യാത്രയിൽ $count സീറ്റുകൾ മാത്രമേ ബാക്കിയുള്ളൂ';
  }

  @override
  String get seatWord => 'സീറ്റ്';
}
