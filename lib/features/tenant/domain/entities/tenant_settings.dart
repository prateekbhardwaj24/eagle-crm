import 'package:equatable/equatable.dart';

class TenantSettings extends Equatable {
  final String primaryColor;
  final String secondaryColor;
  final String currency;
  final String timezone;
  final bool enableProductRecommendations;
  final bool enableAttendance;

  const TenantSettings({
    required this.primaryColor,
    required this.secondaryColor,
    required this.currency,
    required this.timezone,
    this.enableProductRecommendations = false,
    this.enableAttendance = false,
  });

  @override
  List<Object?> get props => [
        primaryColor,
        secondaryColor,
        currency,
        timezone,
        enableProductRecommendations,
        enableAttendance
      ];
}
