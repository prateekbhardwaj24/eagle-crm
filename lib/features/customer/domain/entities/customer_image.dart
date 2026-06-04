import 'package:equatable/equatable.dart';

enum ImageType { before, after, other }

class CustomerImage extends Equatable {
  final String id;
  final String url;
  final ImageType type;
  final DateTime createdAt;
  final String? bookingId;
  final String? notes;

  const CustomerImage({
    required this.id,
    required this.url,
    required this.type,
    required this.createdAt,
    this.bookingId,
    this.notes,
  });

  @override
  List<Object?> get props => [id, url, type, createdAt, bookingId, notes];
}
