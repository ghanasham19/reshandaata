import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/stock_entry.dart';
import '../../domain/repositories/stock_repository.dart';
import '../models/stock_entry_model.dart';

class StockRepositoryImpl implements StockRepository {
  final FirebaseFirestore _firestore;

  StockRepositoryImpl(this._firestore);

  CollectionReference get _stockCollection => _firestore.collection('stock_entries');

  @override
  Future<Either<Failure, Unit>> addStockEntry(StockEntry entry) async {
    try {
      final model = StockEntryModel.fromEntity(entry);
      // Creates a new auto-generated document reference ID automatically
      await _stockCollection.add(model.toMap());
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<StockEntry>>> getStockHistory(String shopId) {
    return _stockCollection
        .where('shopId', isEqualTo: shopId)
        .orderBy('receivedAt', descending: true)
        .snapshots()
        .map<Either<Failure, List<StockEntry>>>((snapshot) {
          try {
            final historyList = snapshot.docs
                .map((doc) => StockEntryModel.fromDocumentSnapshot(doc))
                .toList();
            return Right(historyList);
          } catch (e) {
            return Left(DatabaseFailure(e.toString()));
          }
        });
  }

  @override
  Future<Either<Failure, Map<String, double>>> getCurrentStockBalances(String shopId) async {
    try {
      // In a production PDS system, current balance = total incoming stock - total distributed stock.
      // For our current MVP phase, we aggregate total scanned incoming inventory.
      final snapshot = await _stockCollection.where('shopId', isEqualTo: shopId).get();
      
      final Map<String, double> balances = {};
      
      for (var doc in snapshot.docs) {
        final entry = StockEntryModel.fromDocumentSnapshot(doc);
        final currentQty = balances[entry.itemName] ?? 0.0;
        balances[entry.itemName] = currentQty + entry.quantityInKg;
      }
      
      return Right(balances);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}