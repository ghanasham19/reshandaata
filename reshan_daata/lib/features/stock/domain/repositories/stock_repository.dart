import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/stock_entry.dart';

abstract class StockRepository {
  /// Commits a newly received stock entry into the shop's history.
  Future<Either<Failure, Unit>> addStockEntry(StockEntry entry);

  /// Streams the complete real-time delivery history for a specific shop.
  Stream<Either<Failure, List<StockEntry>>> getStockHistory(String shopId);

  /// Aggregates current total available stock balances for items (e.g., {'Rice': 450.0, 'Wheat': 800.0})
  /// by calculating the sum of incoming stock minus issued distributions.
  Future<Either<Failure, Map<String, double>>> getCurrentStockBalances(String shopId);
}