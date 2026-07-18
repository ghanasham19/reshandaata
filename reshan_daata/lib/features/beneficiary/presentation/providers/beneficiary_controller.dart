import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/beneficiary.dart';
import '../../data/providers/beneficiary_providers.dart';

// --- ACTION STATE (For Add/Update Forms) ---

abstract class BeneficiaryActionState {}
class BeneficiaryActionInitial extends BeneficiaryActionState {}
class BeneficiaryActionLoading extends BeneficiaryActionState {}
class BeneficiaryActionSuccess extends BeneficiaryActionState {}
class BeneficiaryActionError extends BeneficiaryActionState {
  final String message;
  BeneficiaryActionError(this.message);
}

// --- STATE CONTROLLER ---

/// Manages the state of adding or updating a beneficiary.
class BeneficiaryController extends StateNotifier<BeneficiaryActionState> {
  final ref;

  BeneficiaryController(this.ref) : super(BeneficiaryActionInitial());

  Future<void> addBeneficiary(Beneficiary beneficiary) async {
    state = BeneficiaryActionLoading();
    
    final repository = ref.read(beneficiaryRepositoryProvider);
    final result = await repository.addBeneficiary(beneficiary);

    result.fold(
      (failure) => state = BeneficiaryActionError(failure.message),
      (_) => state = BeneficiaryActionSuccess(),
    );
  }

  Future<void> updateBeneficiary(Beneficiary beneficiary) async {
    state = BeneficiaryActionLoading();
    
    final repository = ref.read(beneficiaryRepositoryProvider);
    final result = await repository.updateBeneficiary(beneficiary);

    result.fold(
      (failure) => state = BeneficiaryActionError(failure.message),
      (_) => state = BeneficiaryActionSuccess(),
    );
  }

  void resetState() {
    state = BeneficiaryActionInitial();
  }
}

// --- PROVIDERS ---

/// Provider for the form controller (Add/Edit actions)
final beneficiaryControllerProvider = 
    StateNotifierProvider<BeneficiaryController, BeneficiaryActionState>((ref) {
  return BeneficiaryController(ref);
});

/// StreamProvider to fetch real-time beneficiaries for a specific shop.
/// The `.family` modifier allows us to pass the `shopId` dynamically from the UI.
final beneficiariesStreamProvider = 
    StreamProvider.family<List<Beneficiary>, String>((ref, shopId) {
  
  final repository = ref.watch(beneficiaryRepositoryProvider);
  
  // We map the Stream<Either> into a Stream<List> for the UI to consume easily.
  return repository.getBeneficiaries(shopId).map((eitherResult) {
    return eitherResult.fold(
      (failure) => throw Exception(failure.message), // Riverpod catches this inside its .when(error: ...) state
      (beneficiaries) => beneficiaries,
    );
  });
});