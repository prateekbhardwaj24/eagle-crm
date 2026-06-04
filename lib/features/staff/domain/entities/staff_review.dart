import 'package:equatable/equatable.dart';

class StaffReviewComment extends Equatable {
  final String id;
  final String customerName;
  final double rating;
  final String comment;
  final DateTime date;

  const StaffReviewComment({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  @override
  List<Object?> get props => [id, customerName, rating, comment, date];
}

class StaffReviewSummary extends Equatable {
  final String staffId;
  final double averageRating;
  final int totalReviews;
  final List<StaffReviewComment> recentComments;

  const StaffReviewSummary({
    required this.staffId,
    required this.averageRating,
    required this.totalReviews,
    required this.recentComments,
  });

  @override
  List<Object?> get props => [staffId, averageRating, totalReviews, recentComments];
}
