import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _parseUserDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.now();
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String location;
  final String role;
  final DateTime createdAt;
  final String? shopName;
  final String? pincode;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    this.role = 'Customer',
    required this.createdAt,
    this.shopName,
    this.pincode,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'location': location,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      'shopName': shopName,
      'pincode': pincode,
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      role: map['role'] ?? 'Customer',
      createdAt: _parseUserDateTime(map['createdAt']),
      shopName: map['shopName'],
      pincode: map['pincode'],
    );
  }
}
