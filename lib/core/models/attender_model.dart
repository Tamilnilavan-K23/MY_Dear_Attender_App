import 'package:cloud_firestore/cloud_firestore.dart';

class AttenderModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final int age;
  final String address;
  final List<String> skills;
  final List<String> services; // Services they can provide
  final String verificationStatus; // 'pending', 'verified', 'rejected'
  final double rating;
  final int totalRatings;
  final String? profileImage;
  final String? idProof;
  final String? certificate;
  final double hourlyRate;
  final double halfDayRate;
  final double fullDayRate;
  final bool isAvailable;
  final List<String> availableDays; // ['monday', 'tuesday', etc.]
  final String availableTimeStart; // '09:00'
  final String availableTimeEnd; // '18:00'
  final DateTime createdAt;
  final DateTime updatedAt;

  AttenderModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.address,
    this.skills = const [],
    this.services = const [],
    this.verificationStatus = 'pending',
    this.rating = 0.0,
    this.totalRatings = 0,
    this.profileImage,
    this.idProof,
    this.certificate,
    this.hourlyRate = 0.0,
    this.halfDayRate = 0.0,
    this.fullDayRate = 0.0,
    this.isAvailable = true,
    this.availableDays = const [],
    this.availableTimeStart = '09:00',
    this.availableTimeEnd = '18:00',
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Firestore document
  factory AttenderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttenderModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      age: data['age'] ?? 0,
      address: data['address'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      services: List<String>.from(data['services'] ?? []),
      verificationStatus: data['verification_status'] ?? 'pending',
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalRatings: data['total_ratings'] ?? 0,
      profileImage: data['profile_image'],
      idProof: data['id_proof'],
      certificate: data['certificate'],
      hourlyRate: (data['hourly_rate'] ?? 0.0).toDouble(),
      halfDayRate: (data['half_day_rate'] ?? 0.0).toDouble(),
      fullDayRate: (data['full_day_rate'] ?? 0.0).toDouble(),
      isAvailable: data['is_available'] ?? true,
      availableDays: List<String>.from(data['available_days'] ?? []),
      availableTimeStart: data['available_time_start'] ?? '09:00',
      availableTimeEnd: data['available_time_end'] ?? '18:00',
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
      'skills': skills,
      'services': services,
      'verification_status': verificationStatus,
      'rating': rating,
      'total_ratings': totalRatings,
      'profile_image': profileImage,
      'id_proof': idProof,
      'certificate': certificate,
      'hourly_rate': hourlyRate,
      'half_day_rate': halfDayRate,
      'full_day_rate': fullDayRate,
      'is_available': isAvailable,
      'available_days': availableDays,
      'available_time_start': availableTimeStart,
      'available_time_end': availableTimeEnd,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  AttenderModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    int? age,
    String? address,
    List<String>? skills,
    List<String>? services,
    String? verificationStatus,
    double? rating,
    int? totalRatings,
    String? profileImage,
    String? idProof,
    String? certificate,
    double? hourlyRate,
    double? halfDayRate,
    double? fullDayRate,
    bool? isAvailable,
    List<String>? availableDays,
    String? availableTimeStart,
    String? availableTimeEnd,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttenderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      address: address ?? this.address,
      skills: skills ?? this.skills,
      services: services ?? this.services,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      profileImage: profileImage ?? this.profileImage,
      idProof: idProof ?? this.idProof,
      certificate: certificate ?? this.certificate,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      halfDayRate: halfDayRate ?? this.halfDayRate,
      fullDayRate: fullDayRate ?? this.fullDayRate,
      isAvailable: isAvailable ?? this.isAvailable,
      availableDays: availableDays ?? this.availableDays,
      availableTimeStart: availableTimeStart ?? this.availableTimeStart,
      availableTimeEnd: availableTimeEnd ?? this.availableTimeEnd,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get formatted rating
  String get formattedRating => rating.toStringAsFixed(1);

  // Check if attender is verified
  bool get isVerified => verificationStatus == 'verified';

  // Get rate by duration type
  double getRateByDuration(String durationType) {
    switch (durationType.toLowerCase()) {
      case 'hourly':
        return hourlyRate;
      case 'half_day':
        return halfDayRate;
      case 'full_day':
        return fullDayRate;
      default:
        return hourlyRate;
    }
  }
}
