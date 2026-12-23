class CreateBookingRequest {
  const CreateBookingRequest({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int seats;
}
