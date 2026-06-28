import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/shop_owner.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Concrete implementation of the AuthRepository.
/// This bridges the gap between raw Firebase calls (Data Layer) 
/// and the pure business logic (Domain Layer).
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  // We inject the data source so we can easily mock it during unit testing later.
  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, String>> sendOTP(String phoneNumber) async {
    try {
      // Attempt the raw Firebase call
      final verificationId = await remoteDataSource.sendOTP(phoneNumber);
      // If successful, return the data wrapped in a Right (Success)
      return Right(verificationId);
    } catch (e) {
      // If it fails, catch the error and return a Left (Failure)
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopOwner>> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final shopOwnerModel = await remoteDataSource.verifyOTP(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      // Because ShopOwnerModel extends ShopOwner, this return is perfectly valid
      return Right(shopOwnerModel);
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopOwner?>> getCurrentUser() async {
    try {
      final shopOwnerModel = await remoteDataSource.getCurrentUser();
      return Right(shopOwnerModel);
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await remoteDataSource.signOut();
      // 'unit' is a special fpdart value representing 'void' or 'nothing' on success
      return const Right(unit); 
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }
}