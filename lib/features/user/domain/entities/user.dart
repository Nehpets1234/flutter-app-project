import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final bool isAdmin;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
    this.isAdmin = false,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        profileImage,
        isAdmin,
      ];

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    bool? isAdmin,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  String get displayName => name.isNotEmpty ? name : 'Guest';
  String get initials => name.isNotEmpty
      ? name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').join().toUpperCase()
      : '?';
  bool get hasProfileImage => profileImage != null && profileImage!.isNotEmpty;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      profileImage: json['profileImage'] as String?,
      isAdmin: json['isAdmin'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'isAdmin': isAdmin,
    };
  }
}