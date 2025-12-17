class Staff {
  final String id;
  String name;
  String specialty;
  final String? profileImage;
  double rating;
  int reviewCount;
  final List<String> services; // service IDs
  bool isAvailable;

  Staff({
    required this.id,
    required this.name,
    required this.specialty,
    this.profileImage,
    required this.rating,
    required this.reviewCount,
    required this.services,
    this.isAvailable = true,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      profileImage: json['profileImage'],
      rating: json['rating'],
      reviewCount: json['reviewCount'],
      services: List<String>.from(json['services']),
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'profileImage': profileImage,
      'rating': rating,
      'reviewCount': reviewCount,
      'services': services,
      'isAvailable': isAvailable,
    };
  }
}