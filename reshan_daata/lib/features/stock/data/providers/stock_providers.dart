import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ration_saas/features/stock/data/models/stock_entry_model.dart';
import 'package:ration_saas/features/stock/domain/entities/stock_entry.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/providers/firebase_providers.dart';


// --- CONTRACT ---
abstract class StockRepository {
  Future<Either<Failure, Unit>> addStock(StockEntry entry);
  Stream<Either<Failure, List<StockEntry>>> getStockHistory(String shopId);
}

// --- IMPLEMENTATION ---
class StockRepositoryImpl implements StockRepository {
  final FirebaseFirestore _firestore;
  
  StockRepositoryImpl(this._firestore);

  @override
 @override
  Future<Either<Failure, Unit>> addStock(StockEntry entry) async {
    try {
      // Use the Model to convert to a Map
      final model = StockEntryModel.fromEntity(entry);
      await _firestore.collection('stocks').add(model.toMap());
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<StockEntry>>> getStockHistory(String shopId) {
    return _firestore
        .collection('stocks')
        .where('shopId', isEqualTo: shopId)
        .orderBy('receivedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      try {
        // Use the Model to parse the Firestore snapshot
        final logs = snapshot.docs.map((doc) => StockEntryModel.fromDocumentSnapshot(doc)).toList();
        return Right(logs);
      } catch (e) {
        return Left(DatabaseFailure(e.toString()));
      }
    });
  }
}

// --- PROVIDER ---
final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepositoryImpl(ref.watch(firestoreProvider));
});