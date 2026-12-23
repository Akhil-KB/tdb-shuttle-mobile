class Trip {
  const Trip({
    required this.id,
    required this.routeId,
    required this.departureAt,
    required this.seatCapacity,
    required this.remainingSeats,
  });

  final String id;
  final String routeId;

  /// Instant of departure, stored in UTC.
  final DateTime departureAt;
  final int seatCapacity;
  final int remainingSeats;

  bool get isFull => remainingSeats <= 0;

  bool hasDeparted(DateTime now) => !departureAt.isAfter(now.toUtc());

  bool canBook(DateTime now) => !isFull && !hasDeparted(now);

  Trip copyWith({
    String? id,
    String? routeId,
    DateTime? departureAt,
    int? seatCapacity,
    int? remainingSeats,
  }) {
    return Trip(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      departureAt: departureAt ?? this.departureAt,
      seatCapacity: seatCapacity ?? this.seatCapacity,
      remainingSeats: remainingSeats ?? this.remainingSeats,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Trip &&
        other.id == id &&
        other.routeId == routeId &&
        other.departureAt == departureAt &&
        other.seatCapacity == seatCapacity &&
        other.remainingSeats == remainingSeats;
  }

  @override
  int get hashCode =>
      Object.hash(id, routeId, departureAt, seatCapacity, remainingSeats);
}
