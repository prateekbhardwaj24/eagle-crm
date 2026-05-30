import 'package:equatable/equatable.dart';

class TenantSettings extends Equatable {
  final String primaryColor;
  final bool enableProductRecommendations;
  final bool enableAttendance;

  const TenantSettings({
    required this.primaryColor,
    required this.enableProductRecommendations,
    required this.enableAttendance,
  });

  @override
  List<Object?> get props => [primaryColor, enableProductRecommendations, enableAttendance];
}
