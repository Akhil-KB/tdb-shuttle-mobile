import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/validation/booking_validators.dart';

void main() {
  test('rejects more seats than remain', () {
    expect(validateSeats('11', 10), 'Only 10 seats remain on this trip');
    expect(validateSeats('3', 10), isNull);
  });

  test('requires a valid Indian mobile number', () {
    expect(validatePhone('123'), 'Phone number must be 10 digits');
    expect(validatePhone('987654321'), 'Phone number must be 10 digits');
    expect(validatePhone('98765432101'), 'Phone number must be 10 digits');
    expect(validatePhone('5876543210'), 'Enter a 10-digit Indian mobile number');
    expect(validatePhone('9876543210'), isNull);
  });
}
