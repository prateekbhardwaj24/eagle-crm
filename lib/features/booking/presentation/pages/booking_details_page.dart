import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:intl/intl.dart';

class BookingDetailsPage extends StatelessWidget {
  final String? bookingId;
  final Booking? booking;

  const BookingDetailsPage({super.key, this.bookingId, this.booking});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';
        return BlocProvider(
          create: (context) {
            final bloc = getIt<BookingBloc>();
            if (booking == null && bookingId != null) {
              bloc.add(LoadBookingDetailsRequested(tenantId, bookingId!));
            }
            return bloc;
          },
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              if (state is BookingLoading) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              
              final currentBooking = (state is BookingDetailsLoaded) ? state.booking : booking;

              if (currentBooking == null) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Booking Details')),
                  body: const Center(child: Text('Booking not found')),
                );
              }

              return Scaffold(
                appBar: AppBar(title: const Text('Booking Details')),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, currentBooking),
                      const SizedBox(height: 24),
                      _buildWorkflowStepper(context, currentBooking),
                      const SizedBox(height: 32),
                      _buildDetailsSection(context, currentBooking),
                      const SizedBox(height: 40),
                      _buildActionButtons(context, tenantId, currentBooking),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, Booking booking) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking ID',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            Text(
              booking.bookingId.toUpperCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        _buildStatusChip(booking.status),
      ],
    );
  }

  Widget _buildWorkflowStepper(BuildContext context, Booking booking) {
    final statuses = [
      BookingStatus.booked,
      BookingStatus.confirmed,
      BookingStatus.checkedIn,
      BookingStatus.serviceStarted,
      BookingStatus.serviceCompleted,
      BookingStatus.closed,
    ];

    final currentIndex = statuses.indexOf(booking.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Workflow Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(statuses.length, (index) {
            final isCompleted = index < currentIndex;
            final isCurrent = index == currentIndex;
            final color = isCompleted || isCurrent ? Colors.blue : Colors.grey.shade300;

            return Expanded(
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
                  if (index < statuses.length - 1)
                    Expanded(child: Divider(color: color, thickness: 2)),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDetailsSection(BuildContext context, Booking booking) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildDetailRow(Icons.person, 'Customer', booking.customerId),
            _buildDetailRow(Icons.badge, 'Staff', booking.staffId),
            _buildDetailRow(Icons.spa, 'Service', booking.serviceId),
            _buildDetailRow(Icons.calendar_today, 'Date', DateFormat('MMM dd, yyyy').format(booking.bookingDate)),
            _buildDetailRow(Icons.access_time, 'Time', 
                '${DateFormat('hh:mm a').format(booking.serviceStartTime)} - ${DateFormat('hh:mm a').format(booking.serviceEndTime)}'),
            _buildDetailRow(Icons.payment, 'Payment', booking.paymentStatus.name.toUpperCase()),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue.shade700),
          const SizedBox(width: 12),
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, String tenantId, Booking booking) {
    return Column(
      children: [
        if (booking.status == BookingStatus.confirmed)
          _buildActionButton(context, 'Check In', Colors.orange, () {
            context.read<BookingBloc>().add(UpdateBookingStatusRequested(tenantId, booking, BookingStatus.checkedIn));
          }),
        if (booking.status == BookingStatus.checkedIn)
          _buildActionButton(context, 'Start Service', Colors.purple, () {
            context.read<BookingBloc>().add(UpdateBookingStatusRequested(tenantId, booking, BookingStatus.serviceStarted));
          }),
        if (booking.status == BookingStatus.serviceStarted)
          _buildActionButton(context, 'Complete Service', Colors.teal, () {
            context.read<BookingBloc>().add(UpdateBookingStatusRequested(tenantId, booking, BookingStatus.serviceCompleted));
          }),
        if (booking.status == BookingStatus.serviceCompleted)
          _buildActionButton(context, 'Close Booking', Colors.blue, () {
            context.read<BookingBloc>().add(UpdateBookingStatusRequested(tenantId, booking, BookingStatus.closed));
          }),
        if (booking.status != BookingStatus.closed && booking.status != BookingStatus.cancelled)
          Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: TextButton(
              onPressed: () {
                 context.read<BookingBloc>().add(UpdateBookingStatusRequested(tenantId, booking, BookingStatus.cancelled));
              },
              child: const Text('Cancel Booking', style: TextStyle(color: Colors.red)),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatusChip(BookingStatus status) {
    return Chip(
      label: Text(status.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      backgroundColor: _getStatusColor(status),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.booked: return Colors.blue;
      case BookingStatus.confirmed: return Colors.green;
      case BookingStatus.checkedIn: return Colors.orange;
      case BookingStatus.serviceStarted: return Colors.purple;
      case BookingStatus.serviceCompleted: return Colors.teal;
      case BookingStatus.closed: return Colors.grey;
      case BookingStatus.cancelled: return Colors.red;
      case BookingStatus.feedbackRequested: return Colors.indigo;
    }
  }
}
