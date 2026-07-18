import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ration_saas/features/stock/presentation/providers/inventory_controller.dart';
import 'package:ration_saas/features/stock/presentation/screens/admin_dashboard_screen.dart';
import '../../domain/entities/distribution_record.dart';
import '../../data/providers/distribution_providers.dart';

// 1. IMPORT YOUR DASHBOARD & MATH ENGINE PROVIDERS HERE
// (Make sure to update these paths to match your actual folder structure!)


// --- ACTION STATES ---
abstract class DistributionActionState {}
class DistributionInitial extends DistributionActionState {}
class DistributionLoading extends DistributionActionState {}
class DistributionSuccess extends DistributionActionState {}
class DistributionError extends DistributionActionState {
  final String message;
  DistributionError(this.message);
}

// --- CONTROLLER ---
class DistributionController extends StateNotifier<DistributionActionState> {
  final Ref ref;

  DistributionController(this.ref) : super(DistributionInitial());

  Future<void> confirmDistribution(DistributionRecord record) async {
    state = DistributionLoading();
    
    final repository = ref.read(distributionRepositoryProvider);
    final result = await repository.addDistribution(record);

    result.fold(
      (failure) {
        state = DistributionError(failure.message);
      },
      (_) {
        // ---------------------------------------------------------
        // 2. THE STARTUP FIX: TRIGGER THE DASHBOARD REFRESH
        // ---------------------------------------------------------
        
        // A. Tell the Math Engine to subtract the distributed rice/wheat
        ref.invalidate(monthlyInventoryProvider(record.shopId));
        
        // B. Tell the Ledger to fetch the new family list
        ref.invalidate(recent20DistributionsProvider(record.shopId));
        
        // ---------------------------------------------------------
        
        state = DistributionSuccess();
      },
    );
  }

  void resetState() {
    state = DistributionInitial();
  }
}

// --- PROVIDERS ---
final distributionControllerProvider = 
    StateNotifierProvider<DistributionController, DistributionActionState>((ref) {
  return DistributionController(ref);
});

/// Verifies immediate eligibility during form load
final eligibilityCheckProvider = 
    FutureProvider.family<bool, String>((ref, beneficiaryId) async {
  final repository = ref.watch(distributionRepositoryProvider);
  final result = await repository.hasReceivedRationsThisMonth(beneficiaryId, DateTime.now());
  return result.fold(
    (failure) => throw Exception(failure.message),
    (hasReceived) => hasReceived,
  );
});

/// Streams ALL distribution logs for the current shop to power our dynamic dashboard tabs
final shopDistributionsStreamProvider = 
    StreamProvider.family<List<DistributionRecord>, String>((ref, shopId) {
  final repository = ref.watch(distributionRepositoryProvider);
  return repository.getShopDistributions(shopId).map((eitherResult) {
    return eitherResult.fold(
      (failure) => throw Exception(failure.message),
      (records) => records,
    );
  });
});