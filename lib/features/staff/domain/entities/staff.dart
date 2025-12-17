import 'package:equatable/equatable.dart';

class Staff extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviewCount;
  final List<String> services;
  final String? imageUrl;
  final bool isAvailable;

  const Staff({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviewCount,
    required this.services,
    this.imageUrl,
    this.isAvailable = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        rating,
        reviewCount,
        services,
        imageUrl,
        isAvailable,
      ];

  Staff copyWith({
    String? id,
    String? name,
    String? specialty,
    double? rating,
    int? reviewCount,
    List<String>? services,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      services: services ?? this.services,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  String get displayRating => rating.toStringAsFixed(1);

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      rating: json['rating'],
      reviewCount: json['reviewCount'],
      services: List<String>.from(json['services']),
      imageUrl: json['imageUrl'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'rating': rating,
      'reviewCount': reviewCount,
      'services': services,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
    };
  }
}