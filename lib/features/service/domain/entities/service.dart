import 'package:equatable/equatable.dart';

class Service extends Equatable {
  final String id;
  final String name;
  final String description;
  final int duration; // in minutes
  final double price;
  final String category;
  final String? imageUrl;
  final bool isAvailable;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    required this.category,
    this.imageUrl,
    this.isAvailable = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        duration,
        price,
        category,
        imageUrl,
        isAvailable,
      ];

  Service copyWith({
    String? id,
    String? name,
    String? description,
    int? duration,
    double? price,
    String? category,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get formattedDuration => '$duration min';
  bool get isPopular => price > 50.0; // Simple popularity logic

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      duration: json['duration'],
      price: json['price'],
      category: json['category'],
      imageUrl: json['imageUrl'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'duration': duration,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
    };
  }
}