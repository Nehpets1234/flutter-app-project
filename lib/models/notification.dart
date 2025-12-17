class Notification {
  final String id;
  final String userId; // User who receives the notification
  final String title;
  final String message;
  final String type; // 'appointment_booked', 'appointment_confirmed', 'appointment_cancelled', 'appointment_reminder', 'staff_assigned', 'service_update', 'system'
  final bool read;
  final DateTime createdAt;
  final String? appointmentId; // Reference to appointment if applicable
  final Map<String, dynamic>? metadata; // Additional data

  Notification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.read,
    required this.createdAt,
    this.appointmentId,
    this.metadata,
  });

  /// Create from JSON
  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? 'system',
      read: json['read'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      appointmentId: json['appointmentId'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'read': read,
      'createdAt': createdAt.toIso8601String(),
      'appointmentId': appointmentId,
      'metadata': metadata,
    };
  }

  /// Copy with
  Notification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? type,
    bool? read,
    DateTime? createdAt,
    String? appointmentId,
    Map<String, dynamic>? metadata,
  }) {
    return Notification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      read: read ?? this.read,
      createdAt: createdAt ?? this.createdAt,
      appointmentId: appointmentId ?? this.appointmentId,
      metadata: metadata ?? this.metadata,
    );
  }
}
