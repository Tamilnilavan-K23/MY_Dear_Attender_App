import 'package:flutter/material.dart';

// Authentication Screens
import '../../features/authentication/screens/splash_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/signup_screen.dart';
import '../../features/authentication/screens/profile_setup_screen.dart';

// Home Screens
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/service_details_screen.dart';

// Booking Screens
import '../../features/booking/screens/booking_screen.dart';
import '../../features/booking/screens/calendar_screen.dart';
import '../../features/booking/screens/confirmation_screen.dart';

// Payment Screens
import '../../features/payment/screens/payment_screen.dart';
import '../../features/payment/screens/payment_result_screen.dart';

// Communication Screens
import '../../features/communication/screens/chat_screen.dart';
import '../../features/communication/screens/support_screen.dart';

// Attender Screens
import '../../features/attender/screens/attender_dashboard_screen.dart';
import '../../features/attender/screens/attender_schedule_screen.dart';
import '../../features/attender/screens/attender_earnings_screen.dart';

// Admin Screens
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/verification_screen.dart';

// Feedback Screens
import '../../features/feedback/screens/feedback_screen.dart';
import '../../features/feedback/screens/rating_screen.dart';

class AppRoutes {
  // Route Names
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String profileSetup = '/profile-setup';
  
  static const String home = '/home';
  static const String serviceDetails = '/service-details';
  
  static const String booking = '/booking';
  static const String calendar = '/calendar';
  static const String confirmation = '/confirmation';
  
  static const String payment = '/payment';
  static const String paymentResult = '/payment-result';
  
  static const String chat = '/chat';
  static const String support = '/support';
  
  static const String attenderDashboard = '/attender-dashboard';
  static const String attenderSchedule = '/attender-schedule';
  static const String attenderEarnings = '/attender-earnings';
  
  static const String adminDashboard = '/admin-dashboard';
  static const String verification = '/verification';
  
  static const String feedback = '/feedback';
  static const String rating = '/rating';

  // Routes Map
  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    profileSetup: (context) => const ProfileSetupScreen(),
    
    home: (context) => const HomeScreen(),
    serviceDetails: (context) => const ServiceDetailsScreen(),
    
    booking: (context) => const BookingScreen(),
    calendar: (context) => const CalendarScreen(),
    confirmation: (context) => const ConfirmationScreen(),
    
    payment: (context) => const PaymentScreen(),
    paymentResult: (context) => const PaymentResultScreen(),
    
    chat: (context) => const ChatScreen(),
    support: (context) => const SupportScreen(),
    
    attenderDashboard: (context) => const AttenderDashboardScreen(),
    attenderSchedule: (context) => const AttenderScheduleScreen(),
    attenderEarnings: (context) => const AttenderEarningsScreen(),
    
    adminDashboard: (context) => const AdminDashboardScreen(),
    verification: (context) => const VerificationScreen(),
    
    feedback: (context) => const FeedbackScreen(),
    rating: (context) => const RatingScreen(),
  };
}
