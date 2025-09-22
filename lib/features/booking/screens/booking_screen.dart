import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';
import '../../authentication/providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../../authentication/widgets/custom_text_field.dart';
import '../../authentication/widgets/custom_button.dart';
import '../widgets/attender_selection_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specialInstructionsController = TextEditingController();
  final _addressController = TextEditingController();
  
  Map<String, dynamic>? bookingArgs;
  Map<String, dynamic>? service;
  String? selectedDuration;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeBooking();
    });
  }

  void _initializeBooking() {
    bookingArgs = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (bookingArgs != null) {
      service = bookingArgs!['service'];
      selectedDuration = bookingArgs!['duration'] ?? 'hourly';
      
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      bookingProvider.setSelectedDuration(selectedDuration!);
      bookingProvider.loadAvailableAttenders(service!['id']);
    }
  }

  @override
  void dispose() {
    _specialInstructionsController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _proceedToCalendar() async {
    if (!_formKey.currentState!.validate()) return;
    
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    
    if (bookingProvider.selectedAttender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an attender'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.calendar,
      arguments: {
        'service': service,
        'duration': selectedDuration,
        'specialInstructions': _specialInstructionsController.text.trim(),
        'address': _addressController.text.trim(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking')),
        body: const Center(child: Text('Invalid booking data')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Book ${service!['name']}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Summary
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(int.parse(service!['color'])).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getServiceIcon(service!['icon']),
                            color: Color(int.parse(service!['color'])),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service!['name'],
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                _getDurationText(selectedDuration!),
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${_getDurationPrice(selectedDuration!).toInt()}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(int.parse(service!['color'])),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Select Attender
              Text(
                'Select Attender',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),

              Consumer<BookingProvider>(
                builder: (context, bookingProvider, child) {
                  if (bookingProvider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (bookingProvider.availableAttenders.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.greyLight),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 48,
                            color: AppColors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No attenders available',
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: bookingProvider.availableAttenders.map((attender) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AttenderSelectionCard(
                          attender: attender,
                          isSelected: bookingProvider.selectedAttender?.id == attender.id,
                          onTap: () {
                            bookingProvider.setSelectedAttender(attender);
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Address
              CustomTextField(
                controller: _addressController,
                label: 'Service Address',
                hint: 'Enter the address where service is needed',
                prefixIcon: Icons.location_on_outlined,
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the service address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Special Instructions
              CustomTextField(
                controller: _specialInstructionsController,
                label: 'Special Instructions (Optional)',
                hint: 'Any specific requirements or notes',
                prefixIcon: Icons.note_outlined,
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              // Continue Button
              Consumer<BookingProvider>(
                builder: (context, bookingProvider, child) {
                  return CustomButton(
                    text: 'Continue to Date & Time',
                    onPressed: bookingProvider.isLoading ? null : _proceedToCalendar,
                    isLoading: bookingProvider.isLoading,
                  );
                },
              ),

              const SizedBox(height: 20),

              // Error Message
              Consumer<BookingProvider>(
                builder: (context, bookingProvider, child) {
                  if (bookingProvider.errorMessage != null) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              bookingProvider.errorMessage!,
                              style: GoogleFonts.poppins(
                                color: AppColors.error,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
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

  String _getDurationText(String duration) {
    switch (duration) {
      case 'hourly':
        return 'Hourly Service';
      case 'half_day':
        return 'Half Day Service';
      case 'full_day':
        return 'Full Day Service';
      default:
        return duration;
    }
  }

  double _getDurationPrice(String duration) {
    switch (duration) {
      case 'hourly':
        return service!['hourlyRate'];
      case 'half_day':
        return service!['halfDayRate'];
      case 'full_day':
        return service!['fullDayRate'];
      default:
        return service!['hourlyRate'];
    }
  }
}
