import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/auth/domain/entities/user.dart';
import 'package:eagle_crm/features/auth/domain/repositories/auth_repository.dart';
import 'package:eagle_crm/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/core/storage/secure_storage_service.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  final SecureStorageService secureStorage;
  User? _cachedUser;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
    required this.secureStorage,
  });

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    // --- TEST USER BYPASS ---
    if (email == "admin@eagle.com" && password == "admin123") {
      final testUser = User(
        id: "test-user-001",
        email: "admin@eagle.com",
        name: "Test Admin",
        role: "admin",
        tenantIds: const [],
      );
      _cachedUser = testUser;
      await secureStorage.saveAccessToken('test_access_token');
      await secureStorage.saveRefreshToken('test_refresh_token');
      await secureStorage.saveUser(testUser);
      return Right(testUser);
    }
    // ------------------------

    if (await networkInfo.isConnected) {
      try {
        final authResponse = await remoteDataSource.login(email, password);
        _cachedUser = authResponse.user;
        
        await secureStorage.saveAccessToken(authResponse.accessToken);
        await secureStorage.saveRefreshToken(authResponse.refreshToken);
        await secureStorage.saveUser(authResponse.user);
        
        return Right(authResponse.user);
      } catch (e) {
        return Left(AuthenticationFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    _cachedUser = null;
    await secureStorage.clearAll();
    
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.logout();
      } catch (e) {
        // Log error but proceed with logout
      }
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, User?>> getAuthenticatedUser() async {
    if (_cachedUser != null) {
      return Right(_cachedUser);
    }
    
    try {
      final user = await secureStorage.getUser();
      _cachedUser = user;
      return Right(user);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> refreshToken() async {
    final refreshToken = await secureStorage.getRefreshToken();
    if (refreshToken == null) {
      return const Left(AuthenticationFailure(message: 'No refresh token available'));
    }

    if (await networkInfo.isConnected) {
      try {
        final authResponse = await remoteDataSource.refreshToken(refreshToken);
        _cachedUser = authResponse.user;
        
        await secureStorage.saveAccessToken(authResponse.accessToken);
        await secureStorage.saveRefreshToken(authResponse.refreshToken);
        await secureStorage.saveUser(authResponse.user);
        
        return Right(authResponse.user);
      } catch (e) {
        return Left(AuthenticationFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}


