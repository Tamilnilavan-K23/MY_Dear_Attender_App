import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class BookingsHistoryScreen extends StatefulWidget {
  const BookingsHistoryScreen({super.key});

  @override
  State<BookingsHistoryScreen> createState() => _BookingsHistoryScreenState();
}

class _BookingsHistoryScreenState extends State<BookingsHistoryScreen> {
  int _selectedTabIndex = 0;

  // Mock bookings data for hackathon demo
  final List<Map<String, dynamic>> _activeBookings = [
    {
      'id': 'BK001',
      'serviceName': 'Attender Service',
      'attenderName': 'Priya Sharma',
      'attenderImage': 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
      'date': DateTime.now().add(const Duration(days: 1)),
      'time': '10:00 AM - 2:00 PM',
      'duration': 'Half Day',
      'status': 'Confirmed',
      'amount': 800,
      'address': 'Apollo Hospital, Chennai',
      'phone': '+91 98765 43210',
    },
    {
      'id': 'BK002',
      'serviceName': 'Home Hairstyling',
      'attenderName': 'Meera Nair',
      'attenderImage': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      'date': DateTime.now().add(const Duration(days: 3)),
      'time': '3:00 PM - 5:00 PM',
      'duration': '2 Hours',
      'status': 'Pending',
      'amount': 500,
      'address': 'Home - Anna Nagar, Chennai',
      'phone': '+91 87654 32109',
    },
  ];

  final List<Map<String, dynamic>> _completedBookings = [
    {
      'id': 'BK003',
      'serviceName': 'Attender Service',
      'attenderName': 'Rajesh Kumar',
      'attenderImage': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'time': '9:00 AM - 6:00 PM',
      'duration': 'Full Day',
      'status': 'Completed',
      'amount': 1200,
      'address': 'AIIMS Hospital, Delhi',
      'phone': '+91 76543 21098',
      'rating': 4.8,
      'review': 'Excellent service! Very caring and professional.',
    },
    {
      'id': 'BK004',
      'serviceName': 'Laundry Service',
      'attenderName': 'Lakshmi Devi',
      'attenderImage': 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=150',
      'date': DateTime.now().subtract(const Duration(days: 5)),
      'time': '11:00 AM - 1:00 PM',
      'duration': '2 Hours',
      'status': 'Completed',
      'amount': 300,
      'address': 'Home - T. Nagar, Chennai',
      'phone': '+91 65432 10987',
      'rating': 4.5,
      'review': 'Good service, clothes were well cleaned.',
    },
    {
      'id': 'BK005',
      'serviceName': 'Babysitting',
      'attenderName': 'Anita Reddy',
      'attenderImage': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      'date': DateTime.now().subtract(const Duration(days: 7)),
      'time': '6:00 PM - 10:00 PM',
      'duration': '4 Hours',
      'status': 'Completed',
      'amount': 600,
      'address': 'Home - Velachery, Chennai',
      'phone': '+91 54321 09876',
      'rating': 5.0,
      'review': 'Amazing with kids! Highly recommended.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Bookings',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTabIndex = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 0 ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Active (${_activeBookings.length})',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: _selectedTabIndex == 0 ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTabIndex = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 1 ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'History (${_completedBookings.length})',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: _selectedTabIndex == 1 ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _selectedTabIndex == 0 ? _buildActiveBookings() : _buildCompletedBookings(),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBookings() {
    if (_activeBookings.isEmpty) {
      return _buildEmptyState('No active bookings', 'Your upcoming bookings will appear here');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _activeBookings.length,
      itemBuilder: (context, index) {
        final booking = _activeBookings[index];
        return _buildBookingCard(booking, isActive: true);
      },
    );
  }

  Widget _buildCompletedBookings() {
    if (_completedBookings.isEmpty) {
      return _buildEmptyState('No booking history', 'Your completed bookings will appear here');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _completedBookings.length,
      itemBuilder: (context, index) {
        final booking = _completedBookings[index];
        return _buildBookingCard(booking, isActive: false);
      },
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 64,
            color: AppColors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking, {required bool isActive}) {
    final statusColor = _getStatusColor(booking['status']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${booking['id']}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    booking['status'],
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Service and Attender Info
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.greyLight,
                  backgroundImage: booking['attenderImage'] != null 
                    ? NetworkImage(booking['attenderImage']) 
                    : null,
                  child: booking['attenderImage'] == null 
                    ? Icon(Icons.person, color: AppColors.grey)
                    : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking['serviceName'],
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        booking['attenderName'],
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${booking['amount']}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      booking['duration'],
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Date and Time
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: AppColors.grey),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMM dd, yyyy').format(booking['date']),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: AppColors.grey),
                const SizedBox(width: 8),
                Text(
                  booking['time'],
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Address
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: AppColors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking['address'],
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            
            // Rating and Review (for completed bookings)
            if (!isActive && booking['rating'] != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < booking['rating'].floor() ? Icons.star : Icons.star_border,
                        size: 16,
                        color: Colors.amber,
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    booking['rating'].toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (booking['review'] != null) ...[
                const SizedBox(height: 4),
                Text(
                  booking['review'],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
            
            // Action Buttons
            if (isActive) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // TODO: Implement call functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Calling attender...')),
                        );
                      },
                      icon: const Icon(Icons.phone, size: 16),
                      label: Text(
                        'Call',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Navigate to chat
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Opening chat...')),
                        );
                      },
                      icon: const Icon(Icons.chat, size: 16),
                      label: Text(
                        'Chat',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return AppColors.primary;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.grey;
    }
  }
}
