class ShuttleRoute {
  const ShuttleRoute({
    required this.id,
    required this.origin,
    required this.destination,
  });

  final String id;
  final String origin;
  final String destination;

  String get label => '$origin – $destination';

  ShuttleRoute copyWith({
    String? id,
    String? origin,
    String? destination,
  }) {
    return ShuttleRoute(
      id: id ?? this.id,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShuttleRoute &&
        other.id == id &&
        other.origin == origin &&
        other.destination == destination;
  }

  @override
  int get hashCode => Object.hash(id, origin, destination);
}
