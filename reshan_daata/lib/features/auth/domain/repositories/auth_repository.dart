import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/shop_owner.dart';

/// Abstract contract defining all authentication actions.
/// Implemented in the Data layer, consumed by the Domain/Presentation layers.
abstract class AuthRepository {
  
  /// Initiates phone authentication by sending an OTP to the given phone number.
  /// Returns a [Failure] on the left, or a verification ID [String] on the right.
  Future<Either<Failure, String>> sendOTP(String phoneNumber);

  /// Verifies the OTP entered by the user against the verification ID.
  /// Returns a [Failure] on the left, or the authenticated [ShopOwner] on the right.
  Future<Either<Failure, ShopOwner>> verifyOTP({
    required String verificationId,
    required String smsCode,
  });

  /// Fetches the currently authenticated shop owner session from the system.
  /// Returns null if no user session exists.
  Future<Either<Failure, ShopOwner?>> getCurrentUser();

  /// Logs out the current user and clears active sessions.
  Future<Either<Failure, Unit>> signOut();
}