import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';
import '../providers/booking_provider.dart';
import '../../authentication/widgets/custom_button.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<String, dynamic>? bookingArgs;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingArgs = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      bookingProvider.setSelectedDate(_selectedDay);
    });
  }

  bool _isDaySelectable(DateTime day) {
    // Only allow future dates
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(day.year, day.month, day.day);
    
    return selectedDate.isAfter(today) || selectedDate.isAtSameMomentAs(today);
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!_isDaySelectable(selectedDay)) return;
    
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    bookingProvider.setSelectedDate(selectedDay);
  }

  void _proceedToConfirmation() {
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    
    if (bookingProvider.selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a time slot'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.confirmation,
      arguments: {
        ...bookingArgs!,
        'selectedDate': _selectedDay,
        'selectedTimeSlot': bookingProvider.selectedTimeSlot,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Date & Time'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar
            Container(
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
              child: TableCalendar<Event>(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 90)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                enabledDayPredicate: _isDaySelectable,
                onDaySelected: _onDaySelected,
                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: AppColors.primary,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                  ),
                ),
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  weekendTextStyle: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                  ),
                  holidayTextStyle: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                  ),
                  defaultTextStyle: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                  ),
                  disabledTextStyle: GoogleFonts.poppins(
                    color: AppColors.textLight,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                  weekendStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Time Slots
            Text(
              'Available Time Slots',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            Consumer<BookingProvider>(
              builder: (context, bookingProvider, child) {
                if (_selectedDay == null || bookingProvider.selectedAttender == null) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.greyLight),
                    ),
                    child: Center(
                      child: Text(
                        'Please select a date first',
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }

                final timeSlots = bookingProvider.getAvailableTimeSlots(
                  _selectedDay!,
                  bookingProvider.selectedAttender!,
                );

                if (timeSlots.isEmpty) {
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
                          Icons.schedule,
                          size: 48,
                          color: AppColors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No time slots available for this date',
                          style: GoogleFonts.poppins(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: timeSlots.map((timeSlot) {
                    final isSelected = bookingProvider.selectedTimeSlot == timeSlot;
                    
                    return GestureDetector(
                      onTap: () {
                        bookingProvider.setSelectedTimeSlot(timeSlot);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.greyLight,
                          ),
                        ),
                        child: Text(
                          timeSlot,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 30),

            // Continue Button
            Consumer<BookingProvider>(
              builder: (context, bookingProvider, child) {
                return CustomButton(
                  text: 'Continue to Confirmation',
                  onPressed: bookingProvider.selectedTimeSlot != null 
                      ? _proceedToConfirmation 
                      : null,
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Event class for calendar
class Event {
  final String title;
  
  const Event(this.title);
  
  @override
  String toString() => title;
}
