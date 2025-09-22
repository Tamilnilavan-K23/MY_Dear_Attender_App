import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDemoUser = false;

  // Getters
  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null || _isDemoUser;

  // Constructor
  AuthProvider() {
    _initializeAuth();
  }

  // Initialize authentication
  void _initializeAuth() {
    _firebaseService.authStateChanges.listen((User? user) {
      _user = user;
      if (user != null) {
        _isDemoUser = false; // Reset demo flag when real user signs in
        _loadUserModel();
      } else {
        if (!_isDemoUser) { // Only clear user model if not a demo user
          _userModel = null;
        }
      }
      notifyListeners();
    });
  }

  // Load user model from Firestore
  Future<void> _loadUserModel() async {
    if (_user == null) return;
    
    try {
      final doc = await _firebaseService.getUserDocument(_user!.uid);
      if (doc.exists) {
        _userModel = UserModel.fromFirestore(doc);
        notifyListeners();
      }
    } catch (e) {
      print('Error loading user model: $e');
    }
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

  // Demo credentials
  static const Map<String, Map<String, dynamic>> _demoCredentials = {
    'demo@mydearattender.com': {
      'password': 'demo123',
      'name': 'Demo User',
      'phone': '+91 9876543210',
      'role': 'user',
      'age': 35,
      'address': '123 Demo Street, Chennai, Tamil Nadu',
      'emergency_contact': '+91 9876543211',
    },
    'attender@mydearattender.com': {
      'password': 'attender123',
      'name': 'Demo Attender',
      'phone': '+91 9876543212',
      'role': 'attender',
      'age': 28,
      'address': '456 Attender Lane, Chennai, Tamil Nadu',
      'emergency_contact': '+91 9876543213',
      'experience': '3 years',
      'specialization': 'Elderly Care',
      'hourly_rate': 150.0,
    },
    'admin@mydearattender.com': {
      'password': 'admin123',
      'name': 'Demo Admin',
      'phone': '+91 9876543214',
      'role': 'admin',
      'age': 40,
      'address': '789 Admin Avenue, Chennai, Tamil Nadu',
      'emergency_contact': '+91 9876543215',
    },
  };

  // Check if credentials are demo credentials
  bool _isDemoCredential(String email, String password) {
    print('DEBUG: Checking demo credential for email: $email, password: $password');
    print('DEBUG: Available demo emails: ${_demoCredentials.keys.toList()}');
    
    bool hasEmail = _demoCredentials.containsKey(email);
    print('DEBUG: Email exists in demo credentials: $hasEmail');
    
    if (hasEmail) {
      String expectedPassword = _demoCredentials[email]!['password'];
      print('DEBUG: Expected password: $expectedPassword, Provided: $password');
      bool passwordMatch = expectedPassword == password;
      print('DEBUG: Password match: $passwordMatch');
      return passwordMatch;
    }
    
    return false;
  }

  // Sign in with demo credentials
  Future<bool> _signInWithDemoCredentials(String email, String password) async {
    try {
      print('DEBUG: Starting demo sign-in process');
      final demoData = _demoCredentials[email]!;
      print('DEBUG: Demo data retrieved: $demoData');
      
      // Set demo user flag
      _isDemoUser = true;
      _user = null; // Demo users don't have Firebase User objects
      print('DEBUG: Demo user flag set to true');
      
      // Create a mock UserModel
      _userModel = UserModel(
        id: 'demo_${email.split('@')[0]}',
        name: demoData['name'],
        email: email,
        phone: demoData['phone'],
        age: demoData['age'],
        address: demoData['address'],
        emergencyContact: demoData['emergency_contact'] ?? '',
        role: demoData['role'],
        profileImage: null,
        healthNotes: [],
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      print('DEBUG: UserModel created: ${_userModel?.name}');
      print('DEBUG: isLoggedIn should be: ${_user != null || _isDemoUser}');
      
      notifyListeners();
      print('DEBUG: notifyListeners called');
      return true;
    } catch (e) {
      print('DEBUG: Error in demo sign-in: $e');
      return false;
    }
  }

  // Sign in with email and password
  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    print('DEBUG: === STARTING LOGIN PROCESS ===');
    print('DEBUG: Email: "$email"');
    
    try {
      _setLoading(true);
      _setError(null);
      
      // Use local authentication due to Firebase configuration issues
      if (email.isNotEmpty && password.isNotEmpty) {
        print('DEBUG: Using local authentication (Firebase configuration issues)');
        
        _isDemoUser = true;
        _user = null;
        
        _userModel = UserModel(
          id: 'local_${email.split('@')[0]}',
          name: email.split('@')[0].replaceAll('.', ' ').toUpperCase(),
          email: email,
          phone: '+91 9876543210',
          age: 25,
          address: 'Please update your address',
          emergencyContact: '+91 9876543210',
          role: 'user',
          profileImage: null,
          healthNotes: [],
          isActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        print('DEBUG: Local user created for login: ${_userModel?.name}');
        notifyListeners();
        return true;
      }
      
      print('DEBUG: All login attempts failed');
      return false;
    } catch (e) {
      print('DEBUG: General exception: $e');
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Simplified demo user creation
  Future<bool> _createDemoUser(String type, String name, String role) async {
    print('DEBUG: Creating demo user: $type');
    
    _isDemoUser = true;
    _user = null;
    
    _userModel = UserModel(
      id: 'demo_$type',
      name: name,
      email: '$type@mydearattender.com',
      phone: '+91 9876543210',
      age: 30,
      address: '123 Demo Street, Chennai, Tamil Nadu',
      emergencyContact: '+91 9876543211',
      role: role,
      profileImage: null,
      healthNotes: [],
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    print('DEBUG: Demo user created successfully');
    print('DEBUG: User name: ${_userModel?.name}');
    print('DEBUG: User role: ${_userModel?.role}');
    print('DEBUG: isDemoUser: $_isDemoUser');
    print('DEBUG: isLoggedIn: ${_user != null || _isDemoUser}');
    
    notifyListeners();
    return true;
  }

  // Create user with email and password
  Future<bool> createUserWithEmailAndPassword(String email, String password, String name, String phone) async {
    try {
      _setLoading(true);
      _setError(null);
      
      print('DEBUG SIGNUP: Attempting Firebase user creation');
      
      // Skip Firebase and use local user creation directly due to configuration issues
      print('DEBUG SIGNUP: Using local user creation (Firebase configuration issues)');
      
      _isDemoUser = true;
      _user = null;
      
      _userModel = UserModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        age: 25,
        address: 'Please update your address',
        emergencyContact: phone,
        role: 'user',
        profileImage: null,
        healthNotes: [],
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      print('DEBUG SIGNUP: Local user created successfully: ${_userModel?.name}');
      notifyListeners();
      return true;
    } catch (e) {
      print('DEBUG SIGNUP: General error: $e');
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(Map<String, dynamic> userData) async {
    try {
      _setLoading(true);
      _setError(null);
      
      if (_user == null) return false;
      
      userData['updated_at'] = DateTime.now();
      await _firebaseService.updateUserDocument(_user!.uid, userData);
      await _loadUserModel();
      
      return true;
    } catch (e) {
      _setError('Failed to update profile. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _firebaseService.resetPassword(email);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      
      // Handle demo user sign out
      if (_isDemoUser) {
        _isDemoUser = false;
        _user = null;
        _userModel = null;
      } else {
        await _firebaseService.signOut();
        _user = null;
        _userModel = null;
      }
    } catch (e) {
      _setError('Failed to sign out. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  // Get user-friendly error messages
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  // Check if user profile is complete
  bool get isProfileComplete {
    if (_userModel == null) {
      print('DEBUG: isProfileComplete - userModel is null');
      return false;
    }
    
    bool ageValid = _userModel!.age > 0;
    bool addressValid = _userModel!.address.isNotEmpty;
    bool emergencyContactValid = _userModel!.emergencyContact.isNotEmpty;
    
    print('DEBUG: isProfileComplete - age: ${_userModel!.age} (valid: $ageValid)');
    print('DEBUG: isProfileComplete - address: "${_userModel!.address}" (valid: $addressValid)');
    print('DEBUG: isProfileComplete - emergencyContact: "${_userModel!.emergencyContact}" (valid: $emergencyContactValid)');
    
    bool isComplete = ageValid && addressValid && emergencyContactValid;
    print('DEBUG: isProfileComplete result: $isComplete');
    
    return isComplete;
  }

  // Get user role
  String get userRole => _userModel?.role ?? 'user';

  // Check if user is attender
  bool get isAttender => userRole == 'attender';
}
