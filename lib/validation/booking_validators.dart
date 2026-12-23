enum PhoneIssue { empty, digitCount, invalid }

PhoneIssue? phoneIssue(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) {
    return PhoneIssue.empty;
  }
  if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
    return PhoneIssue.digitCount;
  }
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
    return PhoneIssue.invalid;
  }
  return null;
}

String? validatePilgrimName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter the pilgrim name';
  }
  if (value.trim().length < 2) {
    return 'Name must be at least 2 characters';
  }
  return null;
}

String? validatePhone(String? value) {
  return switch (phoneIssue(value)) {
    PhoneIssue.empty => 'Enter a phone number',
    PhoneIssue.digitCount => 'Phone number must be 10 digits',
    PhoneIssue.invalid => 'Enter a 10-digit Indian mobile number',
    null => null,
  };
}

String? validateSeats(String? value, int remainingSeats) {
  final seats = int.tryParse(value?.trim() ?? '');
  if (seats == null || seats < 1) {
    return 'Enter the number of seats';
  }
  if (seats > remainingSeats) {
    return 'Only $remainingSeats seats remain on this trip';
  }
  return null;
}
