import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/distribution_record.dart';
import '../../domain/repositories/distribution_repository.dart';
import '../models/distribution_record_model.dart';

class DistributionRepositoryImpl implements DistributionRepository {
  final FirebaseFirestore _firestore;

  DistributionRepositoryImpl(this._firestore);

  CollectionReference get _distributionCollection => _firestore.collection('distributions');

  @override
  Future<Either<Failure, Unit>> addDistribution(DistributionRecord record) async {
    try {
      final model = DistributionRecordModel.fromEntity(record);
      await _distributionCollection.add(model.toMap());
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> hasReceivedRationsThisMonth(String beneficiaryId, DateTime currentMonth) async {
    try {
      // Create the boundaries for the current month
      final startOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
      // Moving to month + 1 automatically handles year rollover in Dart!
      final startOfNextMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);

      final snapshot = await _distributionCollection
          .where('beneficiaryId', isEqualTo: beneficiaryId)
          .where('distributedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('distributedAt', isLessThan: Timestamp.fromDate(startOfNextMonth))
          .limit(1) // We only need to know if AT LEAST ONE record exists
          .get();

      return Right(snapshot.docs.isNotEmpty);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<DistributionRecord>>> getShopDistributions(String shopId) {
    return _distributionCollection
        .where('shopId', isEqualTo: shopId)
        .orderBy('distributedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          try {
            final history = snapshot.docs
                .map((doc) => DistributionRecordModel.fromDocumentSnapshot(doc))
                .toList();
            return Right(history);
          } catch (e) {
            return Left(DatabaseFailure(e.toString()));
          }
        });
  }
}