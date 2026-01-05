class AppointmentModel {
  final String id;
  final String userId;
  final String lawyerId;
  final String type; // 'online', 'offline'
  final DateTime requestedDate;
  final DateTime? scheduledDate;
  final String? location; // for offline appointments
  final String? googleMeetLink; // for online appointments
  final String status; // 'pending', 'accepted', 'rejected', 'completed', 'cancelled'
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  AppointmentModel({
    required this.id,
    required this.userId,
    required this.lawyerId,
    required this.type,
    required this.requestedDate,
    this.scheduledDate,
    this.location,
    this.googleMeetLink,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'lawyerId': lawyerId,
      'type': type,
      'requestedDate': requestedDate.toIso8601String(),
      'scheduledDate': scheduledDate?.toIso8601String(),
      'location': location,
      'googleMeetLink': googleMeetLink,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      lawyerId: map['lawyerId'] ?? '',
      type: map['type'] ?? 'offline',
      requestedDate: DateTime.parse(map['requestedDate']),
      scheduledDate: map['scheduledDate'] != null ? DateTime.parse(map['scheduledDate']) : null,
      location: map['location'],
      googleMeetLink: map['googleMeetLink'],
      status: map['status'] ?? 'pending',
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? lawyerId,
    String? type,
    DateTime? requestedDate,
    DateTime? scheduledDate,
    String? location,
    String? googleMeetLink,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      lawyerId: lawyerId ?? this.lawyerId,
      type: type ?? this.type,
      requestedDate: requestedDate ?? this.requestedDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      location: location ?? this.location,
      googleMeetLink: googleMeetLink ?? this.googleMeetLink,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

