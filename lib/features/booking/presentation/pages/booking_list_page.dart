import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class BookingListPage extends StatelessWidget {
  const BookingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';
        return BlocProvider(
          create: (context) => getIt<BookingBloc>()..add(LoadBookings(tenantId)),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Bookings'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    // Refresh logic
                  },
                ),
              ],
            ),
            body: Column(
              children: [
                _buildFilterChips(context),
                Expanded(
                  child: BlocBuilder<BookingBloc, BookingState>(
                    builder: (context, state) {
                      if (state is BookingLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is BookingsLoaded) {
                        return _buildBookingList(context, state.bookings);
                      } else if (state is BookingError) {
                        return Center(child: Text(state.message));
                      }
                      return const Center(child: Text('No bookings found.'));
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // Navigate to Create Booking
              },
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: BookingStatus.values.map((status) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(status.name.toUpperCase()),
              onSelected: (selected) {
                // Filter logic
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBookingList(BuildContext context, List<Booking> bookings) {
    if (bookings.isEmpty) {
      return const Center(child: Text('No bookings available for selected filters.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.isEmpty ? 1 : bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(context, booking);
      },
    );
  }

  Widget _buildBookingCard(BuildContext context, Booking booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => context.push('/bookings/${booking.bookingId}', extra: booking),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking #${booking.bookingId.substring(booking.bookingId.length - 5).toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  _buildStatusBadge(booking.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text('Customer: ${booking.customerId}'), // In real app, show name
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(DateFormat('MMM dd, yyyy • hh:mm a').format(booking.serviceStartTime)),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking.serviceId.toUpperCase(),
                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BookingStatus status) {
    Color color;
    switch (status) {
      case BookingStatus.booked: color = Colors.blue; break;
      case BookingStatus.confirmed: color = Colors.green; break;
      case BookingStatus.checkedIn: color = Colors.orange; break;
      case BookingStatus.serviceStarted: color = Colors.purple; break;
      case BookingStatus.serviceCompleted: color = Colors.teal; break;
      case BookingStatus.closed: color = Colors.grey; break;
      case BookingStatus.cancelled: color = Colors.red; break;
      case BookingStatus.feedbackRequested: color = Colors.indigo; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
