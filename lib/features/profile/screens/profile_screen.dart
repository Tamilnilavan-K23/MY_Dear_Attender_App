import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';
import '../../authentication/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Mock user data for hackathon demo
  final Map<String, dynamic> _userData = {
    'name': 'Tamil Nilavan',
    'email': 'tamil.nilavan@example.com',
    'phone': '+91 98765 43210',
    'address': 'Anna Nagar, Chennai, Tamil Nadu 600040',
    'emergencyContact': '+91 87654 32109',
    'emergencyName': 'Priya Nilavan',
    'joinDate': DateTime(2024, 1, 15),
    'totalBookings': 12,
    'completedBookings': 8,
    'totalSpent': 4500,
    'profileImage': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with Profile Info
              _buildProfileHeader(),
              
              const SizedBox(height: 20),
              
              // Stats Cards
              _buildStatsSection(),
              
              const SizedBox(height: 20),
              
              // Menu Options
              _buildMenuSection(),
              
              const SizedBox(height: 20),
              
              // Logout Button
              _buildLogoutSection(),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile Image
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  backgroundImage: _userData['profileImage'] != null 
                    ? NetworkImage(_userData['profileImage']) 
                    : null,
                  child: _userData['profileImage'] == null
                    ? Icon(Icons.person, size: 50, color: AppColors.grey)
                    : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Photo update feature coming soon!')),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Name and Email
            Text(
              _userData['name'],
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _userData['email'],
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Member since ${_userData['joinDate'].year}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total Bookings',
              _userData['totalBookings'].toString(),
              Icons.calendar_today,
              AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Completed',
              _userData['completedBookings'].toString(),
              Icons.check_circle,
              Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Total Spent',
              '₹${_userData['totalSpent']}',
              Icons.account_balance_wallet,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildMenuCard([
            _buildMenuItem(
              Icons.person_outline,
              'Edit Profile',
              'Update your personal information',
              () => _showEditProfileDialog(),
            ),
            _buildMenuItem(
              Icons.location_on_outlined,
              'Addresses',
              'Manage your saved addresses',
              () => _showAddressesDialog(),
            ),
            _buildMenuItem(
              Icons.contact_phone_outlined,
              'Emergency Contacts',
              'Update emergency contact details',
              () => _showEmergencyContactDialog(),
            ),
          ]),
          
          const SizedBox(height: 16),
          
          _buildMenuCard([
            _buildMenuItem(
              Icons.history,
              'Booking History',
              'View all your past bookings',
              () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Check the Bookings tab for history!')),
              ),
            ),
            _buildMenuItem(
              Icons.favorite_outline,
              'Favorite Attenders',
              'Your preferred service providers',
              () => _showFavoriteAttendersDialog(),
            ),
            _buildMenuItem(
              Icons.payment_outlined,
              'Payment Methods',
              'Manage your payment options',
              () => _showPaymentMethodsDialog(),
            ),
          ]),
          
          const SizedBox(height: 16),
          
          _buildMenuCard([
            _buildMenuItem(
              Icons.notifications_outlined,
              'Notifications',
              'Manage notification preferences',
              () => _showNotificationSettingsDialog(),
            ),
            _buildMenuItem(
              Icons.security_outlined,
              'Privacy & Security',
              'Account security settings',
              () => _showPrivacySettingsDialog(),
            ),
            _buildMenuItem(
              Icons.help_outline,
              'Help & Support',
              'Get help or contact support',
              () => _showHelpDialog(),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: items),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.grey),
      onTap: onTap,
    );
  }

  Widget _buildLogoutSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.logout, color: Colors.red, size: 20),
          ),
          title: Text(
            'Logout',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          subtitle: Text(
            'Sign out of your account',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          onTap: _showLogoutDialog,
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Profile editing feature will be available soon!', style: GoogleFonts.poppins()),
            const SizedBox(height: 16),
            Text('Current Info:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Name: ${_userData['name']}', style: GoogleFonts.poppins(fontSize: 12)),
            Text('Phone: ${_userData['phone']}', style: GoogleFonts.poppins(fontSize: 12)),
            Text('Address: ${_userData['address']}', style: GoogleFonts.poppins(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showAddressesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Saved Addresses', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Home:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            Text(_userData['address'], style: GoogleFonts.poppins(fontSize: 12)),
            const SizedBox(height: 12),
            Text('You can add more addresses in the full version!', style: GoogleFonts.poppins(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showEmergencyContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Emergency Contact', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${_userData['emergencyName']}', style: GoogleFonts.poppins()),
            Text('Phone: ${_userData['emergencyContact']}', style: GoogleFonts.poppins()),
            const SizedBox(height: 12),
            Text('This contact will be notified in case of emergency.', 
                 style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showFavoriteAttendersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Favorite Attenders', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.greyLight,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150'),
                child: null,
              ),
              title: Text('Priya Sharma', style: GoogleFonts.poppins(fontSize: 14)),
              subtitle: Text('Attender Service • 4.9★', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.greyLight,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150'),
                child: null,
              ),
              title: Text('Rajesh Kumar', style: GoogleFonts.poppins(fontSize: 14)),
              subtitle: Text('Attender Service • 4.8★', style: GoogleFonts.poppins(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethodsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Payment Methods', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.credit_card, color: AppColors.primary),
              title: Text('Credit/Debit Card', style: GoogleFonts.poppins()),
              subtitle: Text('**** **** **** 1234', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            ListTile(
              leading: Icon(Icons.account_balance_wallet, color: Colors.green),
              title: Text('UPI Payment', style: GoogleFonts.poppins()),
              subtitle: Text('tamil@paytm', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            const SizedBox(height: 8),
            Text('Payment integration coming soon!', 
                 style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notification Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: Text('Booking Updates', style: GoogleFonts.poppins(fontSize: 14)),
              subtitle: Text('Get notified about booking status', style: GoogleFonts.poppins(fontSize: 12)),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('Chat Messages', style: GoogleFonts.poppins(fontSize: 14)),
              subtitle: Text('Receive chat notifications', style: GoogleFonts.poppins(fontSize: 12)),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('Promotions', style: GoogleFonts.poppins(fontSize: 14)),
              subtitle: Text('Special offers and discounts', style: GoogleFonts.poppins(fontSize: 12)),
              value: false,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Privacy & Security', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.lock_outline, color: AppColors.primary),
              title: Text('Change Password', style: GoogleFonts.poppins()),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.fingerprint, color: AppColors.primary),
              title: Text('Biometric Login', style: GoogleFonts.poppins()),
              trailing: Switch(value: false, onChanged: (value) {}),
            ),
            ListTile(
              leading: Icon(Icons.visibility_off, color: AppColors.primary),
              title: Text('Data Privacy', style: GoogleFonts.poppins()),
              onTap: () {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Help & Support', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.help_outline, color: AppColors.primary),
              title: Text('FAQ', style: GoogleFonts.poppins()),
              subtitle: Text('Frequently asked questions', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            ListTile(
              leading: Icon(Icons.chat_bubble_outline, color: AppColors.primary),
              title: Text('Live Chat', style: GoogleFonts.poppins()),
              subtitle: Text('Chat with our support team', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.primary),
              title: Text('Call Support', style: GoogleFonts.poppins()),
              subtitle: Text('+91 1800-123-4567', style: GoogleFonts.poppins(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement actual logout
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Logout', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
