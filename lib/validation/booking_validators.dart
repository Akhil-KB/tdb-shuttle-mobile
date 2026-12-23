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
  final phone = value?.trim() ?? '';
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
    return 'Enter a 10-digit Indian mobile number';
  }
  return null;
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
