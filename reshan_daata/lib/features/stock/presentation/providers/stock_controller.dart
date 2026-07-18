import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/stock_entry.dart';
import '../../data/providers/stock_providers.dart';

// --- ACTION STATES ---
abstract class StockActionState {}
class StockInitial extends StockActionState {}
class StockLoading extends StockActionState {}
class StockSuccess extends StockActionState {}
class StockError extends StockActionState {
  final String message;
  StockError(this.message);
}

// --- CONTROLLER ---
class StockController extends StateNotifier<StockActionState> {
  final Ref ref;

  StockController(this.ref) : super(StockInitial());

  Future<void> addIncomingStock(StockEntry entry) async {
    state = StockLoading();
    
    final repository = ref.read(stockRepositoryProvider);
    final result = await repository.addStock(entry);

    result.fold(
      (failure) => state = StockError(failure.message),
      (_) => state = StockSuccess(),
    );
  }

  void resetState() {
    state = StockInitial();
  }
}

// --- PROVIDER ---
final stockControllerProvider = 
    StateNotifierProvider<StockController, StockActionState>((ref) {
  return StockController(ref);
});