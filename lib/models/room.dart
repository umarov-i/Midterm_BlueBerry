// Owner: Asadxon.

/// A classroom students can study in when it is free.
class Room {
  const Room({required this.name, required this.building, required this.seats});

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      name: json['name'] as String,
      building: json['building'] as String,
      seats: json['seats'] as int,
    );
  }

  /// e.g. 'B-204'.
  final String name;

  /// e.g. 'B'.
  final String building;
  final int seats;

  Map<String, dynamic> toJson() {
    return {'name': name, 'building': building, 'seats': seats};
  }
}
