import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;
  final String attenderId;
  final String serviceType; // 'attender', 'hairstyling', 'laundry', 'babysitting', 'tuition'
  final String durationType; // 'hourly', 'half_day', 'full_day'
  final DateTime bookingDate;
  final String timeSlot; // '09:00-10:00' or '09:00-13:00' or '09:00-18:00'
  final String status; // 'pending', 'confirmed', 'in_progress', 'completed', 'cancelled'
  final double amount;
  final String? specialInstructions;
  final String? address;
  final Map<String, dynamic>? serviceDetails; // Additional service-specific details
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.attenderId,
    required this.serviceType,
    required this.durationType,
    required this.bookingDate,
    required this.timeSlot,
    this.status = 'pending',
    required this.amount,
    this.specialInstructions,
    this.address,
    this.serviceDetails,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Firestore document
  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      userId: data['user_id'] ?? '',
      attenderId: data['attender_id'] ?? '',
      serviceType: data['service_type'] ?? '',
      durationType: data['duration_type'] ?? '',
      bookingDate: (data['booking_date'] as Timestamp).toDate(),
      timeSlot: data['time_slot'] ?? '',
      status: data['status'] ?? 'pending',
      amount: (data['amount'] ?? 0.0).toDouble(),
      specialInstructions: data['special_instructions'],
      address: data['address'],
      serviceDetails: data['service_details'],
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'attender_id': attenderId,
      'service_type': serviceType,
      'duration_type': durationType,
      'booking_date': Timestamp.fromDate(bookingDate),
      'time_slot': timeSlot,
      'status': status,
      'amount': amount,
      'special_instructions': specialInstructions,
      'address': address,
      'service_details': serviceDetails,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  BookingModel copyWith({
    String? id,
    String? userId,
    String? attenderId,
    String? serviceType,
    String? durationType,
    DateTime? bookingDate,
    String? timeSlot,
    String? status,
    double? amount,
    String? specialInstructions,
    String? address,
    Map<String, dynamic>? serviceDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      attenderId: attenderId ?? this.attenderId,
      serviceType: serviceType ?? this.serviceType,
      durationType: durationType ?? this.durationType,
      bookingDate: bookingDate ?? this.bookingDate,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      address: address ?? this.address,
      serviceDetails: serviceDetails ?? this.serviceDetails,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get formatted booking date
  String get formattedBookingDate {
    return '${bookingDate.day}/${bookingDate.month}/${bookingDate.year}';
  }

  // Get formatted amount
  String get formattedAmount => '₹${amount.toStringAsFixed(2)}';

  // Check if booking is active
  bool get isActive => status == 'confirmed' || status == 'in_progress';

  // Check if booking can be cancelled
  bool get canBeCancelled {
    final now = DateTime.now();
    final timeDifference = bookingDate.difference(now).inHours;
    return status == 'pending' || (status == 'confirmed' && timeDifference > 2);
  }

  // Get status color
  String get statusColor {
    switch (status) {
      case 'pending':
        return 'orange';
      case 'confirmed':
        return 'blue';
      case 'in_progress':
        return 'green';
      case 'completed':
        return 'success';
      case 'cancelled':
        return 'red';
      default:
        return 'grey';
    }
  }

  // Get service type display name
  String get serviceTypeDisplayName {
    switch (serviceType) {
      case 'attender':
        return 'Attender Service';
      case 'hairstyling':
        return 'Home Hairstyling';
      case 'laundry':
        return 'Laundry Service';
      case 'babysitting':
        return 'Babysitting';
      case 'tuition':
        return 'Home Tuition';
      default:
        return serviceType;
    }
  }

  // Get duration display name
  String get durationDisplayName {
    switch (durationType) {
      case 'hourly':
        return 'Hourly';
      case 'half_day':
        return 'Half Day';
      case 'full_day':
        return 'Full Day';
      default:
        return durationType;
    }
  }
}
