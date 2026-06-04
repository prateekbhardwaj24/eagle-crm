import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_actions_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StaffActionsRepository)
class StaffActionsRepositoryImpl implements StaffActionsRepository {
  final Dio dio;
  final NetworkInfo networkInfo;

  StaffActionsRepositoryImpl({required this.dio, required this.networkInfo});

  @override
  Future<Either<Failure, void>> sendReviewRequest(String tenantId, String customerId, String staffId, String? appointmentId) async {
    if (await networkInfo.isConnected) {
      try {
        await dio.post('/tenants/$tenantId/review-requests', data: {
          'customer_id': customerId,
          'staff_id': staffId,
          'appointment_id': appointmentId,
        });
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}


