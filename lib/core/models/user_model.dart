import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final int age;
  final String address;
  final String emergencyContact;
  final String role; // 'user' or 'attender'
  final String? profileImage;
  final List<String> healthNotes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.address,
    required this.emergencyContact,
    required this.role,
    this.profileImage,
    this.healthNotes = const [],
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      age: data['age'] ?? 0,
      address: data['address'] ?? '',
      emergencyContact: data['emergency_contact'] ?? '',
      role: data['role'] ?? 'user',
      profileImage: data['profile_image'],
      healthNotes: List<String>.from(data['health_notes'] ?? []),
      isActive: data['is_active'] ?? true,
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'age': age,
      'address': address,
      'emergency_contact': emergencyContact,
      'role': role,
      'profile_image': profileImage,
      'health_notes': healthNotes,
      'is_active': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    int? age,
    String? address,
    String? emergencyContact,
    String? role,
    String? profileImage,
    List<String>? healthNotes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      healthNotes: healthNotes ?? this.healthNotes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
