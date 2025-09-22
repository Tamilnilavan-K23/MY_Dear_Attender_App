import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/models/attender_model.dart';

class HomeProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  List<AttenderModel> _featuredAttenders = [];
  List<Map<String, dynamic>> _services = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<AttenderModel> get featuredAttenders => _featuredAttenders;
  List<Map<String, dynamic>> get services => _services;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Constructor
  HomeProvider() {
    _initializeServices();
    loadFeaturedAttenders();
  }

  // Initialize services data
  void _initializeServices() {
    _services = [
      {
        'id': 'attender',
        'name': 'Attender Service',
        'description': 'Professional care for hospital visits and daily support',
        'icon': 'medical_services',
        'color': '0xFF2E7D9A',
        'isMainService': true,
        'hourlyRate': 200.0,
        'halfDayRate': 800.0,
        'fullDayRate': 1500.0,
      },
      {
        'id': 'hairstyling',
        'name': 'Home Hairstyling',
        'description': 'Professional hairstyling at your doorstep',
        'icon': 'content_cut',
        'color': '0xFFE91E63',
        'isMainService': false,
        'hourlyRate': 150.0,
        'halfDayRate': 600.0,
        'fullDayRate': 1000.0,
      },
      {
        'id': 'laundry',
        'name': 'Laundry Service',
        'description': 'Pickup, wash, iron and delivery service',
        'icon': 'local_laundry_service',
        'color': '0xFF9C27B0',
        'isMainService': false,
        'hourlyRate': 100.0,
        'halfDayRate': 400.0,
        'fullDayRate': 700.0,
      },
      {
        'id': 'babysitting',
        'name': 'Babysitting',
        'description': 'Trusted care for children up to 10 years',
        'icon': 'child_care',
        'color': '0xFFFF9800',
        'isMainService': false,
        'hourlyRate': 180.0,
        'halfDayRate': 720.0,
        'fullDayRate': 1300.0,
      },
      {
        'id': 'tuition',
        'name': 'Home Tuition',
        'description': 'Subject and concept-based learning at home',
        'icon': 'school',
        'color': '0xFF4CAF50',
        'isMainService': false,
        'hourlyRate': 250.0,
        'halfDayRate': 1000.0,
        'fullDayRate': 1800.0,
      },
    ];
  }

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

  // Load featured attenders
  Future<void> loadFeaturedAttenders() async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firebaseService.firestore
          .collection('attenders')
          .where('verification_status', isEqualTo: 'verified')
          .where('is_available', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(5)
          .get();

      _featuredAttenders = querySnapshot.docs
          .map((doc) => AttenderModel.fromFirestore(doc))
          .toList();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load featured attenders');
      print('Error loading featured attenders: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get service by ID
  Map<String, dynamic>? getServiceById(String serviceId) {
    try {
      return _services.firstWhere((service) => service['id'] == serviceId);
    } catch (e) {
      return null;
    }
  }

  // Get main service (Attender Service)
  Map<String, dynamic> get mainService {
    return _services.firstWhere((service) => service['isMainService'] == true);
  }

  // Get secondary services
  List<Map<String, dynamic>> get secondaryServices {
    return _services.where((service) => service['isMainService'] == false).toList();
  }

  // Search attenders by service and location
  Future<List<AttenderModel>> searchAttenders({
    required String serviceType,
    String? location,
    double? maxDistance,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      Query query = _firebaseService.firestore
          .collection('attenders')
          .where('verification_status', isEqualTo: 'verified')
          .where('is_available', isEqualTo: true)
          .where('services', arrayContains: serviceType);

      final querySnapshot = await query.get();

      final attenders = querySnapshot.docs
          .map((doc) => AttenderModel.fromFirestore(doc))
          .toList();

      // Sort by rating
      attenders.sort((a, b) => b.rating.compareTo(a.rating));

      return attenders;
    } catch (e) {
      _setError('Failed to search attenders');
      print('Error searching attenders: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Get attender by ID
  Future<AttenderModel?> getAttenderById(String attenderId) async {
    try {
      final doc = await _firebaseService.firestore
          .collection('attenders')
          .doc(attenderId)
          .get();

      if (doc.exists) {
        return AttenderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting attender: $e');
      return null;
    }
  }

  // Refresh data
  Future<void> refresh() async {
    await loadFeaturedAttenders();
  }

  // Get service icon by name
  IconData getServiceIcon(String iconName) {
    switch (iconName) {
      case 'medical_services':
        return Icons.medical_services;
      case 'content_cut':
        return Icons.content_cut;
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'child_care':
        return Icons.child_care;
      case 'school':
        return Icons.school;
      default:
        return Icons.help_outline;
    }
  }

  // Get service color
  Color getServiceColor(String colorString) {
    try {
      return Color(int.parse(colorString));
    } catch (e) {
      return Colors.blue;
    }
  }
}
