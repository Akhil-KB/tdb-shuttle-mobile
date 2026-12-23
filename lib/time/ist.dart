import 'package:intl/intl.dart';

/// Indian Standard Time is UTC+05:30 with no daylight saving.
const Duration istOffset = Duration(hours: 5, minutes: 30);

DateTime toIst(DateTime instant) => instant.toUtc().add(istOffset);

DateTime istCalendarDate(DateTime instant) {
  final ist = toIst(instant);
  return DateTime(ist.year, ist.month, ist.day);
}

DateTime istWallTimeToUtc({
  required int year,
  required int month,
  required int day,
  required int hour,
  int minute = 0,
}) {
  return DateTime.utc(year, month, day, hour, minute).subtract(istOffset);
}

String formatIstDate(DateTime instant) {
  final ist = toIst(instant);
  final month = ist.month.toString().padLeft(2, '0');
  final day = ist.day.toString().padLeft(2, '0');
  return '${ist.year}-$month-$day';
}

String formatIstTime(DateTime instant) {
  final ist = toIst(instant);
  final hour = ist.hour.toString().padLeft(2, '0');
  final minute = ist.minute.toString().padLeft(2, '0');
  return '$hour:$minute IST';
}

String formatIstDateTime(DateTime instant) {
  return '${formatIstDate(instant)} ${formatIstTime(instant)}';
}

String formatIstDateLocalized(DateTime instant, String locale) {
  return DateFormat.yMMMMd(locale).format(toIst(instant));
}

String formatIstTimeLocalized(DateTime instant, String locale) {
  final time = DateFormat.Hm(locale).format(toIst(instant));
  return '$time IST';
}

String formatIstDateTimeLocalized(DateTime instant, String locale) {
  return '${formatIstDateLocalized(instant, locale)} ${formatIstTimeLocalized(instant, locale)}';
}
