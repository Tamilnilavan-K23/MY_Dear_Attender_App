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

      // For hackathon demo, use mock data instead of Firebase
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
      
      _featuredAttenders = _getMockAttenders();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load featured attenders');
      print('Error loading featured attenders: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Mock attenders data for hackathon demo
  List<AttenderModel> _getMockAttenders() {
    return [
      AttenderModel(
        id: 'att_001',
        name: 'Priya Sharma',
        email: 'priya.sharma@example.com',
        phone: '+91 98765 43210',
        age: 28,
        address: 'Anna Nagar, Chennai, Tamil Nadu',
        skills: ['Hospital Care', 'Elderly Care', 'Post-Surgery Care'],
        services: ['attender'],
        verificationStatus: 'verified',
        rating: 4.9,
        totalRatings: 127,
        profileImage: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
        hourlyRate: 200.0,
        halfDayRate: 800.0,
        fullDayRate: 1500.0,
        isAvailable: true,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
        availableTimeStart: '08:00',
        availableTimeEnd: '20:00',
        createdAt: DateTime.now().subtract(const Duration(days: 150)),
        updatedAt: DateTime.now(),
      ),
      AttenderModel(
        id: 'att_002',
        name: 'Rajesh Kumar',
        email: 'rajesh.kumar@example.com',
        phone: '+91 87654 32109',
        age: 35,
        address: 'Connaught Place, Delhi, India',
        skills: ['ICU Care', 'Rehabilitation', 'Chronic Care'],
        services: ['attender'],
        verificationStatus: 'verified',
        rating: 4.8,
        totalRatings: 89,
        profileImage: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        hourlyRate: 220.0,
        halfDayRate: 880.0,
        fullDayRate: 1650.0,
        isAvailable: true,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
        availableTimeStart: '06:00',
        availableTimeEnd: '22:00',
        createdAt: DateTime.now().subtract(const Duration(days: 200)),
        updatedAt: DateTime.now(),
      ),
      AttenderModel(
        id: 'att_003',
        name: 'Meera Nair',
        email: 'meera.nair@example.com',
        phone: '+91 76543 21098',
        age: 26,
        address: 'Marine Drive, Kochi, Kerala',
        skills: ['Hair Styling', 'Elderly Care', 'Personal Care'],
        services: ['hairstyling', 'attender'],
        verificationStatus: 'verified',
        rating: 4.7,
        totalRatings: 156,
        profileImage: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
        hourlyRate: 180.0,
        halfDayRate: 720.0,
        fullDayRate: 1350.0,
        isAvailable: true,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
        availableTimeStart: '09:00',
        availableTimeEnd: '19:00',
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
        updatedAt: DateTime.now(),
      ),
      AttenderModel(
        id: 'att_004',
        name: 'Anita Reddy',
        email: 'anita.reddy@example.com',
        phone: '+91 65432 10987',
        age: 32,
        address: 'Banjara Hills, Hyderabad, Telangana',
        skills: ['Child Care', 'Infant Care', 'Patient Care'],
        services: ['babysitting', 'attender'],
        verificationStatus: 'verified',
        rating: 5.0,
        totalRatings: 73,
        profileImage: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
        hourlyRate: 190.0,
        halfDayRate: 760.0,
        fullDayRate: 1425.0,
        isAvailable: true,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
        availableTimeStart: '07:00',
        availableTimeEnd: '21:00',
        createdAt: DateTime.now().subtract(const Duration(days: 180)),
        updatedAt: DateTime.now(),
      ),
      AttenderModel(
        id: 'att_005',
        name: 'Lakshmi Devi',
        email: 'lakshmi.devi@example.com',
        phone: '+91 54321 09876',
        age: 24,
        address: 'Koramangala, Bangalore, Karnataka',
        skills: ['Laundry Care', 'Home Care', 'Basic Medical Support'],
        services: ['laundry', 'attender'],
        verificationStatus: 'verified',
        rating: 4.6,
        totalRatings: 94,
        profileImage: 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=150',
        hourlyRate: 150.0,
        halfDayRate: 600.0,
        fullDayRate: 1125.0,
        isAvailable: true,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
        availableTimeStart: '08:00',
        availableTimeEnd: '18:00',
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now(),
      ),
    ];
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
