class Service {
  final String id;
  String name;
  String description;
  int duration; // in minutes
  double price;
  final String? imageUrl;
  String category;
  bool isAvailable;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    this.imageUrl,
    required this.category,
    this.isAvailable = true,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      duration: json['duration'],
      price: json['price'],
      imageUrl: json['imageUrl'],
      category: json['category'],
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
      'imageUrl': imageUrl,
      'category': category,
      'isAvailable': isAvailable,
    };
  }
}