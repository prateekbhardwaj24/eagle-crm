import 'package:equatable/equatable.dart';

class CustomerFeedback extends Equatable {
  final String id;
  final String bookingId;
  final String customerId;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final String? staffId;

  const CustomerFeedback({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.staffId,
  });

  @override
  List<Object?> get props => [id, bookingId, customerId, rating, comment, createdAt, staffId];
}
