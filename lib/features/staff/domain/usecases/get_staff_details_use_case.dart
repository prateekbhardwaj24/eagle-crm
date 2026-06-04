import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetStaffDetailsUseCase implements UseCase<StaffMember, GetStaffDetailsParams> {
  final StaffRepository repository;

  GetStaffDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, StaffMember>> call(GetStaffDetailsParams params) async {
    // For now, we fetch all staff and filter, or repository can have a direct method
    final result = await repository.getStaff(params.tenantId);
    return result.fold(
      (failure) => Left(failure),
      (staffList) {
        try {
          final member = staffList.firstWhere((s) => s.id == params.staffId);
          return Right(member);
        } catch (e) {
          return Left(ServerFailure(message: 'Staff member not found'));
        }
      },
    );
  }
}

class GetStaffDetailsParams extends Equatable {
  final String tenantId;
  final String staffId;

  const GetStaffDetailsParams({required this.tenantId, required this.staffId});

  @override
  List<Object?> get props => [tenantId, staffId];
}
