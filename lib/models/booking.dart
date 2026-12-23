enum BookingStatus { confirmed, cancelled }

class Booking {
  const Booking({
    required this.id,
    required this.tripId,
    required this.routeId,
    required this.departureAt,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String tripId;
  final String routeId;
  final DateTime departureAt;
  final String pilgrimName;
  final String phone;
  final int seats;
  final BookingStatus status;
  final DateTime createdAt;

  bool get isCancelled => status == BookingStatus.cancelled;

  bool hasDeparted(DateTime now) => !departureAt.isAfter(now.toUtc());

  Booking copyWith({
    String? id,
    String? tripId,
    String? routeId,
    DateTime? departureAt,
    String? pilgrimName,
    String? phone,
    int? seats,
    BookingStatus? status,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      routeId: routeId ?? this.routeId,
      departureAt: departureAt ?? this.departureAt,
      pilgrimName: pilgrimName ?? this.pilgrimName,
      phone: phone ?? this.phone,
      seats: seats ?? this.seats,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Booking &&
        other.id == id &&
        other.tripId == tripId &&
        other.routeId == routeId &&
        other.departureAt == departureAt &&
        other.pilgrimName == pilgrimName &&
        other.phone == phone &&
        other.seats == seats &&
        other.status == status &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        tripId,
        routeId,
        departureAt,
        pilgrimName,
        phone,
        seats,
        status,
        createdAt,
      );
}
