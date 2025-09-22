import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../authentication/providers/auth_provider.dart';
import '../providers/attender_provider.dart';
import '../widgets/dashboard_stats_card.dart';

class AttenderEarningsScreen extends StatefulWidget {
  const AttenderEarningsScreen({super.key});

  @override
  State<AttenderEarningsScreen> createState() => _AttenderEarningsScreenState();
}

class _AttenderEarningsScreenState extends State<AttenderEarningsScreen> {
  String _selectedPeriod = 'monthly';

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
      await attenderProvider.calculateEarnings(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Earnings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'daily',
                child: Text('Today'),
              ),
              const PopupMenuItem(
                value: 'weekly',
                child: Text('This Week'),
              ),
              const PopupMenuItem(
                value: 'monthly',
                child: Text('This Month'),
              ),
              const PopupMenuItem(
                value: 'total',
                child: Text('All Time'),
              ),
            ],
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getPeriodDisplayName(_selectedPeriod),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Earnings Card
              Consumer<AttenderProvider>(
                builder: (context, attenderProvider, child) {
                  final earnings = attenderProvider.earnings;
                  final currentEarnings = earnings[_selectedPeriod] ?? 0.0;
                  
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.success, AppColors.success.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.trending_up,
                              color: Colors.white.withOpacity(0.8),
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '₹${currentEarnings.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${_getPeriodDisplayName(_selectedPeriod)} Earnings',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'After platform fees (15%)',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Earnings Breakdown
              Text(
                'Earnings Breakdown',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Consumer<AttenderProvider>(
                builder: (context, attenderProvider, child) {
                  final earnings = attenderProvider.earnings;
                  
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DashboardStatsCard(
                              title: 'Today',
                              value: '₹${(earnings['daily'] ?? 0).toStringAsFixed(0)}',
                              icon: Icons.today,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DashboardStatsCard(
                              title: 'This Week',
                              value: '₹${(earnings['weekly'] ?? 0).toStringAsFixed(0)}',
                              icon: Icons.date_range,
                              color: AppColors.info,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DashboardStatsCard(
                              title: 'This Month',
                              value: '₹${(earnings['monthly'] ?? 0).toStringAsFixed(0)}',
                              icon: Icons.calendar_month,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DashboardStatsCard(
                              title: 'All Time',
                              value: '₹${(earnings['total'] ?? 0).toStringAsFixed(0)}',
                              icon: Icons.account_balance_wallet,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30),

              // Performance Stats
              Text(
                'Performance Stats',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Consumer<AttenderProvider>(
                builder: (context, attenderProvider, child) {
                  final stats = attenderProvider.getBookingStatistics();
                  
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildStatRow('Total Bookings', stats['total']?.toString() ?? '0'),
                        _buildStatRow('Completed', stats['completed']?.toString() ?? '0'),
                        _buildStatRow('Pending', stats['pending']?.toString() ?? '0'),
                        _buildStatRow('Cancelled', stats['cancelled']?.toString() ?? '0'),
                        const Divider(height: 24),
                        _buildStatRow(
                          'Success Rate',
                          '${_calculateSuccessRate(stats)}%',
                          isHighlight: true,
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // Payout Information
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.info.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Payout Information',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '• Payouts are processed weekly on Fridays\n'
                      '• Platform fee: 15% of total booking amount\n'
                      '• Minimum payout amount: ₹500\n'
                      '• Earnings are transferred to your registered bank account\n'
                      '• Tax deductions apply as per government regulations',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isHighlight ? AppColors.success : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String _getPeriodDisplayName(String period) {
    switch (period) {
      case 'daily':
        return 'TODAY';
      case 'weekly':
        return 'WEEK';
      case 'monthly':
        return 'MONTH';
      case 'total':
        return 'ALL TIME';
      default:
        return period.toUpperCase();
    }
  }

  int _calculateSuccessRate(Map<String, int> stats) {
    final total = stats['total'] ?? 0;
    final completed = stats['completed'] ?? 0;
    
    if (total == 0) return 0;
    return ((completed / total) * 100).round();
  }
}
