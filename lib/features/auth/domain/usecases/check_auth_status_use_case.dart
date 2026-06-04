import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/auth/domain/entities/user.dart';
import 'package:eagle_crm/features/auth/domain/repositories/auth_repository.dart';

@injectable
class CheckAuthStatusUseCase implements UseCase<User?, NoParams> {
  final AuthRepository repository;

  CheckAuthStatusUseCase(this.repository);

  @override
  Future<Either<Failure, User?>> call(NoParams params) async {
    return await repository.getAuthenticatedUser();
  }
}
