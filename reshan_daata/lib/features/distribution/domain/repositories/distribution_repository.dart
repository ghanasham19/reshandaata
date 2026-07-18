import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/distribution_record.dart';

abstract class DistributionRepository {
  /// Saves a new transaction to the database
  Future<Either<Failure, Unit>> addDistribution(DistributionRecord record);

  /// Checks if a specific beneficiary has already received rations in the current month/year
  Future<Either<Failure, bool>> hasReceivedRationsThisMonth(String beneficiaryId, DateTime currentMonth);

  /// Streams the total transaction history for the shop
  Stream<Either<Failure, List<DistributionRecord>>> getShopDistributions(String shopId);
}