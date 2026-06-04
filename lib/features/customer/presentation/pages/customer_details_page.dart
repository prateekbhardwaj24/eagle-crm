import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer_image.dart';
import 'package:eagle_crm/features/customer/domain/entities/feedback.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/customer/presentation/bloc/customer_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CustomerDetailsPage extends StatefulWidget {
  final String? customerId;
  final Customer? customer;

  const CustomerDetailsPage({super.key, this.customerId, this.customer});

  @override
  State<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';

        return BlocProvider(
          create: (context) {
            final bloc = getIt<CustomerBloc>();
            final id = widget.customer?.id ?? widget.customerId;
            if (id != null) {
              if (widget.customer == null) {
                bloc.add(GetCustomerDetailsRequested(tenantId, id));
              }
              bloc.add(GetCustomerHistoryRequested(tenantId, id));
              bloc.add(LoadCustomerImagesRequested(tenantId, id));
              bloc.add(LoadCustomerFeedbackRequested(tenantId, id));
            }
            return bloc;
          },
          child: BlocBuilder<CustomerBloc, CustomerState>(
            builder: (context, state) {
              if (state is CustomerLoading && widget.customer == null) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }

              final currentCustomer = (state is CustomerDetailsLoaded) ? state.customer : widget.customer;

              if (currentCustomer == null) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Customer Details')),
                  body: const Center(child: Text('Customer not found')),
                );
              }

              return Scaffold(
                appBar: AppBar(
                  title: const Text('Customer Details'),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Edit Customer coming soon!')),
                        );
                      },
                    ),
                  ],
                  bottom: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'History'),
                      Tab(text: 'Images'),
                      Tab(text: 'Stats'),
                    ],
                  ),
                ),
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(currentCustomer),
                    _buildHistoryTab(context, tenantId, currentCustomer.id),
                    _buildImagesTab(context, tenantId, currentCustomer.id),
                    _buildStatsTab(currentCustomer),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildOverviewTab(Customer customer) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue.withValues(alpha: 0.1),
              child: Text(
                customer.name[0].toUpperCase(),
                style: const TextStyle(fontSize: 40, color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoSection('Contact Information', [
            _buildInfoRow(Icons.person, 'Name', customer.name),
            _buildInfoRow(Icons.phone, 'Phone', customer.phone),
            _buildInfoRow(Icons.email, 'Email', customer.email ?? 'Not provided'),
          ]),
          const SizedBox(height: 24),
          _buildInfoSection('Engagement', [
            _buildInfoRow(Icons.calendar_today, 'Last Visit', 
              customer.lastVisit != null ? DateFormat('MMM dd, yyyy').format(customer.lastVisit!) : 'Never'),
          ]),
          const SizedBox(height: 24),
          _buildLatestFeedbackSection(),
          const SizedBox(height: 24),
          if (customer.tags.isNotEmpty) ...[
            const Text('Tags', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: customer.tags.map((tag) => Chip(
                label: Text(tag),
                backgroundColor: Colors.blue.withValues(alpha: 0.05),
                side: BorderSide(color: Colors.blue.withValues(alpha: 0.1)),
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLatestFeedbackSection() {
    return BlocBuilder<CustomerBloc, CustomerState>(
      builder: (context, state) {
        if (state is CustomerFeedbackLoaded && state.feedbackList.isNotEmpty) {
          final feedback = state.feedbackList.first;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Latest Feedback', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(5, (index) => Icon(
                        index < feedback.rating ? Icons.star : Icons.star_border,
                        color: Colors.orange,
                        size: 16,
                      )),
                    ),
                    const SizedBox(height: 8),
                    Text(feedback.comment, style: const TextStyle(fontStyle: FontStyle.italic)),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM dd, yyyy').format(feedback.createdAt),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHistoryTab(BuildContext context, String tenantId, String customerId) {
    return BlocBuilder<CustomerBloc, CustomerState>(
      builder: (context, state) {
        if (state is CustomerLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is CustomerHistoryLoaded) {
          if (state.history.isEmpty) {
            return const Center(child: Text('No booking history found.'));
          }
          return ListView.builder(
            itemCount: state.history.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final booking = state.history[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.history, color: Colors.blue),
                  ),
                  title: Text(
                    'Service: ${booking.serviceId}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Staff: ${booking.staffId}'),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('MMM dd, yyyy • hh:mm a').format(booking.bookingDate),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusChip(booking.status.name),
                      const SizedBox(height: 4),
                      if (booking.status.name == 'serviceCompleted')
                        const Icon(Icons.rate_review, size: 16, color: Colors.orange)
                      else
                        const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                    ],
                  ),
                  onTap: () {
                    if (booking.status.name == 'serviceCompleted') {
                      _showFeedbackDialog(context, tenantId, booking);
                    } else {
                      context.push('/bookings/${booking.bookingId}', extra: booking);
                    }
                  },
                ),
              );
            },
          );
        } else if (state is CustomerFailure) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const Center(child: Text('Loading history...'));
      },
    );
  }

  Widget _buildImagesTab(BuildContext context, String tenantId, String customerId) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Before & After Gallery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showImageSourceActionSheet(context, tenantId, customerId),
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<CustomerBloc, CustomerState>(
            builder: (context, state) {
              if (state is CustomerLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is CustomerImagesLoaded) {
                if (state.images.isEmpty) {
                  return const Center(child: Text('No images yet. Add some to track progress!'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: state.images.length,
                  itemBuilder: (context, index) {
                    final image = state.images[index];
                    return _buildImageCard(image);
                  },
                );
              } else if (state is CustomerFailure) {
                return Center(child: Text('Error: ${state.message}'));
              }
              return const Center(child: Text('Please wait...'));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(CustomerImage image) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: image.url,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: Colors.grey.shade200),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                image.type.name.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                ),
              ),
              child: Text(
                DateFormat('MMM dd, yyyy').format(image.createdAt),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceActionSheet(BuildContext context, String tenantId, String customerId) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUploadImage(context, tenantId, customerId, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUploadImage(context, tenantId, customerId, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(BuildContext context, String tenantId, String customerId, ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source, imageQuality: 70);
    if (image != null) {
      if (!context.mounted) return;
      
      final ImageType? type = await showDialog<ImageType>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Select Image Type'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, ImageType.before),
              child: const Text('Before'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, ImageType.after),
              child: const Text('After'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, ImageType.other),
              child: const Text('Other'),
            ),
          ],
        ),
      );

      if (type != null && context.mounted) {
        context.read<CustomerBloc>().add(UploadCustomerImageRequested(
          tenantId: tenantId,
          customerId: customerId,
          imageFile: File(image.path),
          type: type,
        ));
      }
    }
  }

  void _showFeedbackDialog(BuildContext context, String tenantId, Booking booking) {
    final TextEditingController commentController = TextEditingController();
    double rating = 5.0;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Rate Service'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.orange,
                    ),
                    onPressed: () => setState(() => rating = index + 1.0),
                  );
                }),
              ),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(hintText: 'Add a comment...'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                context.read<CustomerBloc>().add(SubmitCustomerFeedbackRequested(
                  tenantId,
                  CustomerFeedback(
                    id: '',
                    bookingId: booking.bookingId,
                    customerId: booking.customerId,
                    rating: rating,
                    comment: commentController.text,
                    createdAt: DateTime.now(),
                    staffId: booking.staffId,
                  ),
                ));
                Navigator.pop(dialogContext);
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'servicecompleted':
        color = Colors.green;
        break;
      case 'confirmed':
        color = Colors.blue;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatsTab(Customer customer) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('Customer Insights coming soon!', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
