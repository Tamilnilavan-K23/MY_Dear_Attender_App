import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';
import '../providers/home_provider.dart';
import '../widgets/attender_card.dart';
import '../../authentication/widgets/custom_button.dart';

class ServiceDetailsScreen extends StatefulWidget {
  const ServiceDetailsScreen({super.key});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  Map<String, dynamic>? service;
  String selectedDuration = 'hourly';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    service = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
  }

  @override
  Widget build(BuildContext context) {
    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Service Details')),
        body: const Center(child: Text('Service not found')),
      );
    }

    final color = Color(int.parse(service!['color']));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                service!['name'],
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getServiceIcon(service!['icon']),
                    size: 80,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Description
                  Container(
                    width: double.infinity,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About This Service',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          service!['description'],
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Pricing Options
                  Container(
                    width: double.infinity,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pricing Options',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Duration Options
                        _buildDurationOption(
                          'hourly',
                          'Hourly',
                          '₹${service!['hourlyRate'].toInt()}',
                          'Perfect for short tasks',
                          color,
                        ),
                        const SizedBox(height: 12),
                        _buildDurationOption(
                          'half_day',
                          'Half Day',
                          '₹${service!['halfDayRate'].toInt()}',
                          '4-5 hours of service',
                          color,
                        ),
                        const SizedBox(height: 12),
                        _buildDurationOption(
                          'full_day',
                          'Full Day',
                          '₹${service!['fullDayRate'].toInt()}',
                          '8-9 hours of service',
                          color,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Features
                  Container(
                    width: double.infinity,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What\'s Included',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._getServiceFeatures().map((feature) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  feature,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )).toList(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Available Attenders (for attender service)
                  if (service!['id'] == 'attender')
                    Consumer<HomeProvider>(
                      builder: (context, homeProvider, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Available Attenders',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    // TODO: Navigate to all attenders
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
                            if (homeProvider.featuredAttenders.isNotEmpty)
                              SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: homeProvider.featuredAttenders.length,
                                  itemBuilder: (context, index) {
                                    final attender = homeProvider.featuredAttenders[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: index < homeProvider.featuredAttenders.length - 1 ? 16 : 0,
                                      ),
                                      child: AttenderCard(
                                        attender: attender,
                                        onTap: () {
                                          // TODO: Navigate to attender details
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 20),
                          ],
                        );
                      },
                    ),

                  // Book Now Button
                  CustomButton(
                    text: AppStrings.bookNow,
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.booking,
                        arguments: {
                          'service': service,
                          'duration': selectedDuration,
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationOption(
    String value,
    String title,
    String price,
    String description,
    Color color,
  ) {
    final isSelected = selectedDuration == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDuration = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? color : AppColors.greyLight,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? color.withOpacity(0.05) : Colors.transparent,
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: selectedDuration,
              onChanged: (val) {
                setState(() {
                  selectedDuration = val!;
                });
              },
              activeColor: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        price,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getServiceIcon(String iconName) {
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

  List<String> _getServiceFeatures() {
    switch (service!['id']) {
      case 'attender':
        return [
          'Verified and trained professionals',
          'Hospital visit assistance',
          'Medical appointment support',
          'Safe transportation',
          'Emergency contact available',
          'Insurance coverage included',
        ];
      case 'hairstyling':
        return [
          'Professional hair stylists',
          'All equipment provided',
          'Hair wash and styling',
          'Flexible timing',
          'Hygiene protocols followed',
        ];
      case 'laundry':
        return [
          'Pickup and delivery service',
          'Washing and ironing',
          'Eco-friendly detergents',
          'Same day service available',
          'Damage protection',
        ];
      case 'babysitting':
        return [
          'Background verified sitters',
          'Age-appropriate activities',
          'Meal preparation',
          'Emergency protocols',
          'Regular updates to parents',
        ];
      case 'tuition':
        return [
          'Qualified tutors',
          'Customized learning plans',
          'Progress tracking',
          'Flexible scheduling',
          'All subjects covered',
        ];
      default:
        return ['Professional service', 'Quality guaranteed', 'Flexible timing'];
    }
  }
}
