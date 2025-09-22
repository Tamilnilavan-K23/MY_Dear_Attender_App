import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/attender_model.dart';

class BookingProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  List<AttenderModel> _availableAttenders = [];
  List<BookingModel> _userBookings = [];
  AttenderModel? _selectedAttender;
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  String _selectedDuration = 'hourly';
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<AttenderModel> get availableAttenders => _availableAttenders;
  List<BookingModel> get userBookings => _userBookings;
  AttenderModel? get selectedAttender => _selectedAttender;
  DateTime? get selectedDate => _selectedDate;
  String? get selectedTimeSlot => _selectedTimeSlot;
  String get selectedDuration => _selectedDuration;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Set selected attender
  void setSelectedAttender(AttenderModel? attender) {
    _selectedAttender = attender;
    notifyListeners();
  }

  // Set selected date
  void setSelectedDate(DateTime? date) {
    _selectedDate = date;
    _selectedTimeSlot = null; // Reset time slot when date changes
    notifyListeners();
  }

  // Set selected time slot
  void setSelectedTimeSlot(String? timeSlot) {
    _selectedTimeSlot = timeSlot;
    notifyListeners();
  }

  // Set selected duration
  void setSelectedDuration(String duration) {
    _selectedDuration = duration;
    notifyListeners();
  }

  // Load available attenders for a service
  Future<void> loadAvailableAttenders(String serviceType) async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firebaseService.firestore
          .collection('attenders')
          .where('verification_status', isEqualTo: 'verified')
          .where('is_available', isEqualTo: true)
          .where('services', arrayContains: serviceType)
          .get();

      _availableAttenders = querySnapshot.docs
          .map((doc) => AttenderModel.fromFirestore(doc))
          .toList();

      // Sort by rating
      _availableAttenders.sort((a, b) => b.rating.compareTo(a.rating));

      notifyListeners();
    } catch (e) {
      _setError('Failed to load available attenders');
      print('Error loading attenders: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load user bookings
  Future<void> loadUserBookings(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firebaseService.firestore
          .collection('bookings')
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      _userBookings = querySnapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load bookings');
      print('Error loading bookings: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get available time slots for a date and attender
  List<String> getAvailableTimeSlots(DateTime date, AttenderModel attender) {
    final List<String> timeSlots = [];
    
    // Generate time slots based on duration
    switch (_selectedDuration) {
      case 'hourly':
        for (int hour = 9; hour <= 17; hour++) {
          timeSlots.add('${hour.toString().padLeft(2, '0')}:00-${(hour + 1).toString().padLeft(2, '0')}:00');
        }
        break;
      case 'half_day':
        timeSlots.addAll([
          '09:00-13:00',
          '14:00-18:00',
        ]);
        break;
      case 'full_day':
        timeSlots.add('09:00-18:00');
        break;
    }

    // TODO: Filter out already booked slots
    return timeSlots;
  }

  // Create a new booking
  Future<bool> createBooking({
    required String userId,
    required String serviceType,
    required Map<String, dynamic> serviceDetails,
    String? specialInstructions,
    String? address,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      if (_selectedAttender == null || _selectedDate == null || _selectedTimeSlot == null) {
        _setError('Please complete all booking details');
        return false;
      }

      final amount = _selectedAttender!.getRateByDuration(_selectedDuration);
      
      final bookingData = {
        'user_id': userId,
        'attender_id': _selectedAttender!.id,
        'service_type': serviceType,
        'duration_type': _selectedDuration,
        'booking_date': Timestamp.fromDate(_selectedDate!),
        'time_slot': _selectedTimeSlot!,
        'status': 'pending',
        'amount': amount,
        'special_instructions': specialInstructions,
        'address': address,
        'service_details': serviceDetails,
        'created_at': Timestamp.fromDate(DateTime.now()),
        'updated_at': Timestamp.fromDate(DateTime.now()),
      };

      await _firebaseService.createBooking(bookingData);
      
      // Reset booking state
      _selectedAttender = null;
      _selectedDate = null;
      _selectedTimeSlot = null;
      _selectedDuration = 'hourly';
      
      return true;
    } catch (e) {
      _setError('Failed to create booking');
      print('Error creating booking: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update booking status
  Future<bool> updateBookingStatus(String bookingId, String status) async {
    try {
      _setLoading(true);
      _setError(null);

      await _firebaseService.firestore
          .collection('bookings')
          .doc(bookingId)
          .update({
        'status': status,
        'updated_at': Timestamp.fromDate(DateTime.now()),
      });

      // Update local booking list
      final index = _userBookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _userBookings[index] = _userBookings[index].copyWith(
          status: status,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update booking');
      print('Error updating booking: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Cancel booking
  Future<bool> cancelBooking(String bookingId) async {
    return await updateBookingStatus(bookingId, 'cancelled');
  }

  // Get booking by ID
  BookingModel? getBookingById(String bookingId) {
    try {
      return _userBookings.firstWhere((booking) => booking.id == bookingId);
    } catch (e) {
      return null;
    }
  }

  // Get upcoming bookings
  List<BookingModel> get upcomingBookings {
    final now = DateTime.now();
    return _userBookings
        .where((booking) => 
            booking.bookingDate.isAfter(now) && 
            (booking.status == 'pending' || booking.status == 'confirmed'))
        .toList();
  }

  // Get past bookings
  List<BookingModel> get pastBookings {
    final now = DateTime.now();
    return _userBookings
        .where((booking) => 
            booking.bookingDate.isBefore(now) || 
            booking.status == 'completed' || 
            booking.status == 'cancelled')
        .toList();
  }

  // Calculate total amount including taxes
  double calculateTotalAmount() {
    if (_selectedAttender == null) return 0.0;
    
    final baseAmount = _selectedAttender!.getRateByDuration(_selectedDuration);
    const taxRate = 0.18; // 18% GST
    const serviceCharge = 50.0;
    
    final taxes = baseAmount * taxRate;
    return baseAmount + taxes + serviceCharge;
  }

  // Get booking summary
  Map<String, dynamic> getBookingSummary() {
    if (_selectedAttender == null) return {};
    
    final baseAmount = _selectedAttender!.getRateByDuration(_selectedDuration);
    const taxRate = 0.18;
    const serviceCharge = 50.0;
    final taxes = baseAmount * taxRate;
    final totalAmount = baseAmount + taxes + serviceCharge;
    
    return {
      'baseAmount': baseAmount,
      'serviceCharge': serviceCharge,
      'taxes': taxes,
      'totalAmount': totalAmount,
    };
  }

  // Reset booking state
  void resetBookingState() {
    _selectedAttender = null;
    _selectedDate = null;
    _selectedTimeSlot = null;
    _selectedDuration = 'hourly';
    _availableAttenders.clear();
    notifyListeners();
  }
}
