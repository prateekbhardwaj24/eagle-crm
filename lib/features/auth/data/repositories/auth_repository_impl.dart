import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/auth/domain/entities/user.dart';
import 'package:eagle_crm/features/auth/domain/repositories/auth_repository.dart';
import 'package:eagle_crm/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eagle_crm/core/platform/network_info.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  User? _cachedUser;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.login(email, password);
        _cachedUser = user;
        return Right(user);
      } catch (e) {
        return Left(AuthenticationFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    _cachedUser = null;
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.logout();
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, User?>> getAuthenticatedUser() async {
    return Right(_cachedUser);
  }
}
