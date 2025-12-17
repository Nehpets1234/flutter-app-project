import 'package:intl/intl.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}

class Appointment {
  final String id;
  final String customerId;
  final String serviceId;
  final String? staffId;
  final DateTime dateTime;
  final int duration; // in minutes
  final double totalPrice;
  AppointmentStatus status;
  final String? notes;

  Appointment({
    required this.id,
    required this.customerId,
    required this.serviceId,
    this.staffId,
    required this.dateTime,
    required this.duration,
    required this.totalPrice,
    this.status = AppointmentStatus.pending,
    this.notes,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      customerId: json['customerId'],
      serviceId: json['serviceId'],
      staffId: json['staffId'],
      dateTime: DateTime.parse(json['dateTime']),
      duration: json['duration'],
      totalPrice: json['totalPrice'],
      status: AppointmentStatus.values[json['status']],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'serviceId': serviceId,
      'staffId': staffId,
      'dateTime': dateTime.toIso8601String(),
      'duration': duration,
      'totalPrice': totalPrice,
      'status': status.index,
      'notes': notes,
    };
  }

  String get formattedDate => DateFormat('MMM dd, yyyy').format(dateTime);
  String get formattedTime => DateFormat('hh:mm a').format(dateTime);
  String get formattedDateTime => DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);

  Appointment copyWith({
    String? id,
    String? customerId,
    String? serviceId,
    String? staffId,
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
      staffId: staffId ?? this.staffId,
      dateTime: dateTime ?? this.dateTime,
      duration: duration ?? this.duration,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}