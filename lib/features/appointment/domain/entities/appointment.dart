import 'package:equatable/equatable.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  pending_reschedule_approval,
  pending_cancellation_approval,
}

class Appointment extends Equatable {
  final String id;
  final String customerId;
  final String serviceId;
  final String? serviceName; // Added for notifications
  final String? staffId;
  final String? staffName; // Added for notifications
  final DateTime dateTime;
  final int duration; // in minutes
  final double totalPrice;
  final AppointmentStatus status;
  final String? notes;

  const Appointment({
    required this.id,
    required this.customerId,
    required this.serviceId,
    this.serviceName,
    this.staffId,
    this.staffName,
    required this.dateTime,
    required this.duration,
    required this.totalPrice,
    this.status = AppointmentStatus.pending,
    this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        customerId,
        serviceId,
        serviceName,
        staffId,
        staffName,
        dateTime,
        duration,
        totalPrice,
        status,
        notes,
      ];

  Appointment copyWith({
    String? id,
    String? customerId,
    String? serviceId,
    String? serviceName,
    String? staffId,
    String? staffName,
    DateTime? dateTime,
    int? duration,
    double? totalPrice,
    AppointmentStatus? status,
    String? notes,
  }) {
    return Appointment(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      dateTime: dateTime ?? this.dateTime,
      duration: duration ?? this.duration,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  String get formattedDate => '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  String get formattedTime => '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  String get formattedDateTime => '$formattedDate at $formattedTime';

  factory Appointment.fromJson(Map<String, dynamic> json) {
    try {
      // Handle totalPrice as either int or double
      var totalPrice = json['totalPrice'];
      if (totalPrice is int) {
        totalPrice = totalPrice.toDouble();
      }
      
      // Handle duration as int
      var duration = json['duration'];
      if (duration is double) {
        duration = duration.toInt();
      }
      
      // Handle status safely (accept int index or string name)
      var statusValue = json['status'];
      var status = AppointmentStatus.pending;
      if (statusValue is int && statusValue >= 0 && statusValue < AppointmentStatus.values.length) {
        status = AppointmentStatus.values[statusValue];
      } else if (statusValue is String) {
        final normalized = statusValue.toLowerCase();
        try {
          status = AppointmentStatus.values.firstWhere((e) => e.toString().split('.').last.toLowerCase() == normalized);
        } catch (_) {
          // fallback to pending
        }
      }
      // Parse dateTime; default to now if absent or invalid
      DateTime parsedDateTime;
      try {
        parsedDateTime = json['dateTime'] != null
            ? DateTime.parse(json['dateTime'])
            : DateTime.now();
      } catch (_) {
        parsedDateTime = DateTime.now();
      }

      // Ensure totalPrice is a double
      double parsedTotalPrice;
      if (totalPrice == null) {
        parsedTotalPrice = 0.0;
      } else if (totalPrice is int) {
        parsedTotalPrice = totalPrice.toDouble();
      } else if (totalPrice is double) {
        parsedTotalPrice = totalPrice;
      } else {
        parsedTotalPrice = double.tryParse(totalPrice.toString()) ?? 0.0;
      }

      return Appointment(
        id: json['id'] ?? '',
        customerId: json['customerId'] ?? '',
        serviceId: json['serviceId'] ?? '',
        serviceName: json['serviceName'],
        staffId: json['staffId'],
        staffName: json['staffName'],
        dateTime: parsedDateTime,
        duration: duration ?? 0,
        totalPrice: parsedTotalPrice,
        status: status,
        notes: json['notes'],
      );
    } catch (e) {
      print('❌ Error parsing Appointment from JSON: $e');
      print('   JSON: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
      return {
      'id': id,
      'customerId': customerId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'staffId': staffId,
      'staffName': staffName,
      'dateTime': dateTime.toIso8601String(),
      'duration': duration,
      'totalPrice': totalPrice,
      'status': status.toString().split('.').last,
      'notes': notes,
    };
  }
}