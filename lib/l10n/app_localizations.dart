import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim shuttle booking'**
  String get appSubtitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @searchBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the phone number used for the booking.'**
  String get searchBookingsHint;

  /// No description provided for @bookingIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking id'**
  String get bookingIdLabel;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @routeName.
  ///
  /// In en, this message translates to:
  /// **'{origin} – {destination}'**
  String routeName(String origin, String destination);

  /// No description provided for @placeNilakkal.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal'**
  String get placeNilakkal;

  /// No description provided for @placePamba.
  ///
  /// In en, this message translates to:
  /// **'Pamba'**
  String get placePamba;

  /// No description provided for @placeErumely.
  ///
  /// In en, this message translates to:
  /// **'Erumely'**
  String get placeErumely;

  /// No description provided for @routeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Choose a shuttle route'**
  String get routeSemantics;

  /// No description provided for @dateSemantics.
  ///
  /// In en, this message translates to:
  /// **'Travel date {date}'**
  String dateSemantics(String date);

  /// No description provided for @tripSemantics.
  ///
  /// In en, this message translates to:
  /// **'Trip at {time}, {status}'**
  String tripSemantics(String time, String status);

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String seatsLeft(int count);

  /// No description provided for @departed.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get departed;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @changeTrip.
  ///
  /// In en, this message translates to:
  /// **'Change trip'**
  String get changeTrip;

  /// No description provided for @bookSeats.
  ///
  /// In en, this message translates to:
  /// **'Book seats'**
  String get bookSeats;

  /// No description provided for @pilgrimName.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim name'**
  String get pilgrimName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @seatCount.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get seatCount;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @bookingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get bookingInProgress;

  /// No description provided for @tripDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed.'**
  String get tripDeparted;

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'This trip is full.'**
  String get tripFull;

  /// No description provided for @cannotBookDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed and cannot be booked.'**
  String get cannotBookDeparted;

  /// No description provided for @cannotBookFull.
  ///
  /// In en, this message translates to:
  /// **'This trip is full and cannot be booked.'**
  String get cannotBookFull;

  /// No description provided for @bookingFailedNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the booking service. Please try again.'**
  String get bookingFailedNetwork;

  /// No description provided for @bookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booked {seats} seat(s). Booking id {id}.'**
  String bookingSuccess(int seats, String id);

  /// No description provided for @routesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load routes. Please try again.'**
  String get routesLoadError;

  /// No description provided for @tripsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load trips. Please try again.'**
  String get tripsLoadError;

  /// No description provided for @noRoutes.
  ///
  /// In en, this message translates to:
  /// **'No routes are available.'**
  String get noRoutes;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips on this date.'**
  String get noTrips;

  /// No description provided for @pickRoute.
  ///
  /// In en, this message translates to:
  /// **'Pick a route to see trips.'**
  String get pickRoute;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @findBookings.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get findBookings;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings for this phone number.'**
  String get noBookings;

  /// No description provided for @bookingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings. Please try again.'**
  String get bookingsLoadError;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @cancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking?'**
  String get cancelConfirmTitle;

  /// No description provided for @cancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Cancel {seats} seat(s) on {when}?'**
  String cancelConfirmBody(int seats, String when);

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @cannotCancelDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed, so the booking cannot be cancelled.'**
  String get cannotCancelDeparted;

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancellation failed. The booking is still active.'**
  String get cancelFailed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @malayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get malayalam;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the pilgrim name'**
  String get nameRequired;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number'**
  String get phoneRequired;

  /// No description provided for @phoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be 10 digits'**
  String get phoneDigits;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit Indian mobile number'**
  String get phoneInvalid;

  /// No description provided for @phoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter exactly 10 digits'**
  String get phoneHelper;

  /// No description provided for @toastBooked.
  ///
  /// In en, this message translates to:
  /// **'Seats booked successfully.'**
  String get toastBooked;

  /// No description provided for @toastCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get toastCancelled;

  /// No description provided for @toastDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed.'**
  String get toastDeparted;

  /// No description provided for @toastFull.
  ///
  /// In en, this message translates to:
  /// **'This trip is full.'**
  String get toastFull;

  /// No description provided for @toastFormInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get toastFormInvalid;

  /// No description provided for @seatsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of seats'**
  String get seatsRequired;

  /// No description provided for @seatsTooMany.
  ///
  /// In en, this message translates to:
  /// **'Only {count} seats remain on this trip'**
  String seatsTooMany(int count);

  /// No description provided for @seatWord.
  ///
  /// In en, this message translates to:
  /// **'seat(s)'**
  String get seatWord;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
