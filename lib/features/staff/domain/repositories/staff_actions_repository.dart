import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';

abstract class StaffActionsRepository {
  Future<Either<Failure, void>> sendReviewRequest(String tenantId, String customerId, String staffId, String? appointmentId);
}
