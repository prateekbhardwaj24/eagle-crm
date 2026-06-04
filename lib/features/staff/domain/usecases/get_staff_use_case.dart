import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetStaffUseCase implements UseCase<List<StaffMember>, String> {
  final StaffRepository repository;

  GetStaffUseCase(this.repository);

  @override
  Future<Either<Failure, List<StaffMember>>> call(String tenantId) async {
    return await repository.getStaff(tenantId);
  }
}
