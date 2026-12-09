class EventRegistration {
  final int id;
  final String studentName;
  final String eventName;
  final String description;
  final bool isRegistered;
  final double latitude;
  final double longitude;

  EventRegistration({
    required this.id,
    required this.studentName,
    required this.eventName,
    required this.description,
    this.isRegistered = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  EventRegistration copyWith({
    int? id,
    String? studentName,
    String? eventName,
    String? description,
    bool? isRegistered,
    double? latitude,
    double? longitude,
  }) {
    return EventRegistration(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      eventName: eventName ?? this.eventName,
      description: description ?? this.description,
      isRegistered: isRegistered ?? this.isRegistered,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory EventRegistration.fromJson(Map<String, dynamic> json) {
    return EventRegistration(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: (json['studentName'] as String?) ?? '',
      eventName: (json['eventName'] as String?) ?? (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? (json['body'] as String?) ?? '',
      isRegistered: (json['isRegistered'] as bool?) ?? false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentName': studentName,
      'eventName': eventName,
      'description': description,
      'isRegistered': isRegistered,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}