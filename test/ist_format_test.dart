import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/time/ist.dart';

void main() {
  test('formats IST wall times with AM and PM', () {
    expect(
      formatIstTime(DateTime.utc(2026, 12, 23, 0, 30)), // 06:00 IST
      '6:00 AM IST',
    );
    expect(
      formatIstTime(DateTime.utc(2026, 12, 23, 6, 30)), // 12:00 IST
      '12:00 PM IST',
    );
    expect(
      formatIstTime(DateTime.utc(2026, 12, 23, 12, 30)), // 18:00 IST
      '6:00 PM IST',
    );
  });
}
