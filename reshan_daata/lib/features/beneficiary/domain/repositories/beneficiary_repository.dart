import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/beneficiary.dart';

/// Contract defining all database operations for Beneficiaries.
/// Implemented in the Data layer, consumed by the Presentation layer.
abstract class BeneficiaryRepository {
  
  /// Adds a new ration card holder to the shopkeeper's account.
  Future<Either<Failure, Unit>> addBeneficiary(Beneficiary beneficiary);

  /// Fetches all beneficiaries attached to a specific shop.
  /// Streams are preferred here to support real-time updates and Firestore's native offline caching.
  Stream<Either<Failure, List<Beneficiary>>> getBeneficiaries(String shopId);

  /// Updates an existing beneficiary's details (e.g., family size, phone number).
  Future<Either<Failure, Unit>> updateBeneficiary(Beneficiary beneficiary);

  /// Searches for a beneficiary by their unique Ration Card Number within a specific shop.
  Future<Either<Failure, Option<Beneficiary>>> searchByCardNumber({
    required String shopId,
    required String cardNumber,
  });
}