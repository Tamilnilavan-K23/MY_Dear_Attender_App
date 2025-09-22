import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  // Singleton pattern
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Getters
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;
  FirebaseStorage get storage => _storage;
  FirebaseMessaging get messaging => _messaging;

  // Collections
  CollectionReference get users => _firestore.collection('users');
  CollectionReference get attenders => _firestore.collection('attenders');
  CollectionReference get bookings => _firestore.collection('bookings');
  CollectionReference get payments => _firestore.collection('payments');
  CollectionReference get messages => _firestore.collection('messages');
  CollectionReference get services => _firestore.collection('services');
  CollectionReference get feedback => _firestore.collection('feedback');

  // Initialize Firebase services
  Future<void> initialize() async {
    // Request notification permissions
    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Get FCM token
    String? token = await _messaging.getToken();
    print('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received foreground message: ${message.notification?.title}');
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  // Current user
  User? get currentUser => _auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print('Sign in error: $e');
      rethrow;
    }
  }

  // Create user with email and password
  Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print('Sign up error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Reset password error: $e');
      rethrow;
    }
  }

  // Create user document
  Future<void> createUserDocument(String uid, Map<String, dynamic> userData) async {
    try {
      await users.doc(uid).set(userData);
    } catch (e) {
      print('Create user document error: $e');
      rethrow;
    }
  }

  // Get user document
  Future<DocumentSnapshot> getUserDocument(String uid) async {
    try {
      return await users.doc(uid).get();
    } catch (e) {
      print('Get user document error: $e');
      rethrow;
    }
  }

  // Update user document
  Future<void> updateUserDocument(String uid, Map<String, dynamic> data) async {
    try {
      await users.doc(uid).update(data);
    } catch (e) {
      print('Update user document error: $e');
      rethrow;
    }
  }

  // Create booking
  Future<DocumentReference> createBooking(Map<String, dynamic> bookingData) async {
    try {
      return await bookings.add(bookingData);
    } catch (e) {
      print('Create booking error: $e');
      rethrow;
    }
  }

  // Get user bookings
  Stream<QuerySnapshot> getUserBookings(String userId) {
    return bookings
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  // Get attender bookings
  Stream<QuerySnapshot> getAttenderBookings(String attenderId) {
    return bookings
        .where('attender_id', isEqualTo: attenderId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  // Send message
  Future<void> sendMessage(Map<String, dynamic> messageData) async {
    try {
      await messages.add(messageData);
    } catch (e) {
      print('Send message error: $e');
      rethrow;
    }
  }

  // Get chat messages
  Stream<QuerySnapshot> getChatMessages(String chatId) {
    return messages
        .where('chat_id', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Upload file to Firebase Storage
  Future<String> uploadFile(String path, List<int> bytes) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(bytes as Uint8List);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Upload file error: $e');
      rethrow;
    }
  }
}

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
}
