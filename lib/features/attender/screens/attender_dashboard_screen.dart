import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';
import '../../authentication/providers/auth_provider.dart';
import '../providers/attender_provider.dart';
import '../widgets/dashboard_stats_card.dart';
import '../widgets/booking_request_card.dart';
import '../widgets/availability_toggle.dart';

class AttenderDashboardScreen extends StatefulWidget {
  const AttenderDashboardScreen({super.key});

  @override
  State<AttenderDashboardScreen> createState() => _AttenderDashboardScreenState();
}

class _AttenderDashboardScreenState extends State<AttenderDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attenderProvider = Provider.of<AttenderProvider>(context, listen: false);
    
    if (authProvider.user != null) {
      await attenderProvider.refreshData(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Consumer2<AuthProvider, AttenderProvider>(
                  builder: (context, authProvider, attenderProvider, child) {
                    return Row(
                      children: [
                        // Profile Avatar
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: attenderProvider.attenderProfile?.profileImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(25),
                                  child: Image.network(
                                    attenderProvider.attenderProfile!.profileImage!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                        size: 24,
                                      );
                                    },
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 24,
                                ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // Greeting and Name
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                attenderProvider.attenderProfile?.name ?? 
                                authProvider.userModel?.name ?? 'Attender',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        
                        // Verification Badge
                        if (attenderProvider.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified,
                                  color: AppColors.success,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Availability Toggle
                Consumer2<AuthProvider, AttenderProvider>(
                  builder: (context, authProvider, attenderProvider, child) {
                    return AvailabilityToggle(
                      isAvailable: attenderProvider.attenderProfile?.isAvailable ?? false,
                      onToggle: (isAvailable) async {
                        if (authProvider.user != null) {
                          await attenderProvider.updateAvailability(
                            authProvider.user!.uid,
                            isAvailable,
                          );
                        }
                      },
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Stats Cards
                Consumer<AttenderProvider>(
                  builder: (context, attenderProvider, child) {
                    final stats = attenderProvider.getBookingStatistics();
                    final earnings = attenderProvider.earnings;
                    
                    return Row(
                      children: [
                        Expanded(
                          child: DashboardStatsCard(
                            title: 'Today\'s Bookings',
                            value: attenderProvider.todayBookings.length.toString(),
                            icon: Icons.today,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DashboardStatsCard(
                            title: 'Monthly Earnings',
                            value: '₹${(earnings['monthly'] ?? 0).toStringAsFixed(0)}',
                            icon: Icons.account_balance_wallet,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 12),

                Consumer<AttenderProvider>(
                  builder: (context, attenderProvider, child) {
                    return Row(
                      children: [
                        Expanded(
                          child: DashboardStatsCard(
                            title: 'Rating',
                            value: attenderProvider.averageRating.toStringAsFixed(1),
                            icon: Icons.star,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DashboardStatsCard(
                            title: 'Total Reviews',
                            value: attenderProvider.totalReviews.toString(),
                            icon: Icons.rate_review,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 30),

                // Today's Bookings
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Today\'s Bookings',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.attenderSchedule);
                      },
                      child: Text(
                        'View All',
                        style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Consumer<AttenderProvider>(
                  builder: (context, attenderProvider, child) {
                    if (attenderProvider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (attenderProvider.todayBookings.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.greyLight),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 48,
                              color: AppColors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No bookings for today',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: attenderProvider.todayBookings.map((booking) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: BookingRequestCard(
                            booking: booking,
                            onAccept: () async {
                              await attenderProvider.acceptBooking(booking.id);
                            },
                            onReject: () async {
                              await attenderProvider.rejectBooking(booking.id);
                            },
                            onStart: () async {
                              await attenderProvider.startService(booking.id);
                            },
                            onComplete: () async {
                              await attenderProvider.completeService(booking.id);
                            },
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // Quick Actions
                Text(
                  'Quick Actions',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        'Schedule',
                        Icons.schedule,
                        AppColors.primary,
                        () {
                          Navigator.pushNamed(context, AppRoutes.attenderSchedule);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionCard(
                        'Earnings',
                        Icons.account_balance_wallet,
                        AppColors.success,
                        () {
                          Navigator.pushNamed(context, AppRoutes.attenderEarnings);
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }
}
