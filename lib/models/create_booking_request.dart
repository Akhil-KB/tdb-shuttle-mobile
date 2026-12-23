class CreateBookingRequest {
  const CreateBookingRequest({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
    required this.idempotencyKey,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int seats;

  /// Client-generated key reused on retry so a lost response cannot
  /// create a second booking.
  final String idempotencyKey;
}
