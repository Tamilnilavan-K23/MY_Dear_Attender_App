import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/attender_model.dart';

class AttenderProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  AttenderModel? _attenderProfile;
  List<BookingModel> _attenderBookings = [];
  List<BookingModel> _todayBookings = [];
  List<BookingModel> _upcomingBookings = [];
  Map<String, double> _earnings = {};
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  AttenderModel? get attenderProfile => _attenderProfile;
  List<BookingModel> get attenderBookings => _attenderBookings;
  List<BookingModel> get todayBookings => _todayBookings;
  List<BookingModel> get upcomingBookings => _upcomingBookings;
  Map<String, double> get earnings => _earnings;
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

  // Load attender profile
  Future<void> loadAttenderProfile(String attenderId) async {
    try {
      _setLoading(true);
      _setError(null);

      final doc = await _firebaseService.firestore
          .collection('attenders')
          .doc(attenderId)
          .get();

      if (doc.exists) {
        _attenderProfile = AttenderModel.fromFirestore(doc);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to load attender profile');
      print('Error loading attender profile: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load attender bookings
  Future<void> loadAttenderBookings(String attenderId) async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firebaseService.firestore
          .collection('bookings')
          .where('attender_id', isEqualTo: attenderId)
          .orderBy('booking_date', descending: false)
          .get();

      _attenderBookings = querySnapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();

      _categorizeBookings();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load bookings');
      print('Error loading attender bookings: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Categorize bookings
  void _categorizeBookings() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    _todayBookings = _attenderBookings.where((booking) {
      final bookingDate = DateTime(
        booking.bookingDate.year,
        booking.bookingDate.month,
        booking.bookingDate.day,
      );
      return bookingDate.isAtSameMomentAs(today) &&
          (booking.status == 'confirmed' || booking.status == 'in_progress');
    }).toList();

    _upcomingBookings = _attenderBookings.where((booking) {
      final bookingDate = DateTime(
        booking.bookingDate.year,
        booking.bookingDate.month,
        booking.bookingDate.day,
      );
      return bookingDate.isAfter(today) &&
          (booking.status == 'confirmed' || booking.status == 'pending');
    }).toList();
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
      final index = _attenderBookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _attenderBookings[index] = _attenderBookings[index].copyWith(
          status: status,
          updatedAt: DateTime.now(),
        );
        _categorizeBookings();
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update booking status');
      print('Error updating booking status: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Accept booking
  Future<bool> acceptBooking(String bookingId) async {
    return await updateBookingStatus(bookingId, 'confirmed');
  }

  // Start service
  Future<bool> startService(String bookingId) async {
    return await updateBookingStatus(bookingId, 'in_progress');
  }

  // Complete service
  Future<bool> completeService(String bookingId) async {
    return await updateBookingStatus(bookingId, 'completed');
  }

  // Reject booking
  Future<bool> rejectBooking(String bookingId) async {
    return await updateBookingStatus(bookingId, 'cancelled');
  }

  // Calculate earnings
  Future<void> calculateEarnings(String attenderId) async {
    try {
      _setLoading(true);
      _setError(null);

      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startOfDay = DateTime(now.year, now.month, now.day);

      // Get completed bookings
      final querySnapshot = await _firebaseService.firestore
          .collection('bookings')
          .where('attender_id', isEqualTo: attenderId)
          .where('status', isEqualTo: 'completed')
          .get();

      final completedBookings = querySnapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();

      double totalEarnings = 0;
      double monthlyEarnings = 0;
      double weeklyEarnings = 0;
      double dailyEarnings = 0;

      for (final booking in completedBookings) {
        final amount = booking.amount * 0.85; // 85% after platform fee
        totalEarnings += amount;

        if (booking.bookingDate.isAfter(startOfMonth)) {
          monthlyEarnings += amount;
        }

        if (booking.bookingDate.isAfter(startOfWeek)) {
          weeklyEarnings += amount;
        }

        if (booking.bookingDate.isAfter(startOfDay)) {
          dailyEarnings += amount;
        }
      }

      _earnings = {
        'total': totalEarnings,
        'monthly': monthlyEarnings,
        'weekly': weeklyEarnings,
        'daily': dailyEarnings,
      };

      notifyListeners();
    } catch (e) {
      _setError('Failed to calculate earnings');
      print('Error calculating earnings: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update availability
  Future<bool> updateAvailability(String attenderId, bool isAvailable) async {
    try {
      _setLoading(true);
      _setError(null);

      await _firebaseService.firestore
          .collection('attenders')
          .doc(attenderId)
          .update({
        'is_available': isAvailable,
        'updated_at': Timestamp.fromDate(DateTime.now()),
      });

      if (_attenderProfile != null) {
        _attenderProfile = _attenderProfile!.copyWith(
          isAvailable: isAvailable,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update availability');
      print('Error updating availability: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update attender profile
  Future<bool> updateAttenderProfile(String attenderId, Map<String, dynamic> data) async {
    try {
      _setLoading(true);
      _setError(null);

      data['updated_at'] = Timestamp.fromDate(DateTime.now());
      
      await _firebaseService.firestore
          .collection('attenders')
          .doc(attenderId)
          .update(data);

      // Reload profile
      await loadAttenderProfile(attenderId);
      
      return true;
    } catch (e) {
      _setError('Failed to update profile');
      print('Error updating attender profile: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get booking statistics
  Map<String, int> getBookingStatistics() {
    final total = _attenderBookings.length;
    final completed = _attenderBookings.where((b) => b.status == 'completed').length;
    final pending = _attenderBookings.where((b) => b.status == 'pending').length;
    final cancelled = _attenderBookings.where((b) => b.status == 'cancelled').length;

    return {
      'total': total,
      'completed': completed,
      'pending': pending,
      'cancelled': cancelled,
    };
  }

  // Get average rating
  double get averageRating => _attenderProfile?.rating ?? 0.0;

  // Get total reviews
  int get totalReviews => _attenderProfile?.totalRatings ?? 0;

  // Check if attender is verified
  bool get isVerified => _attenderProfile?.isVerified ?? false;

  // Get verification status
  String get verificationStatus => _attenderProfile?.verificationStatus ?? 'pending';

  // Refresh all data
  Future<void> refreshData(String attenderId) async {
    await Future.wait([
      loadAttenderProfile(attenderId),
      loadAttenderBookings(attenderId),
      calculateEarnings(attenderId),
    ]);
  }
}
