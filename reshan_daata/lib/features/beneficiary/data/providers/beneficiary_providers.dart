import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../repositories/beneficiary_repository_impl.dart';

/// Provider exposing the concrete implementation of the Beneficiary Repository
final beneficiaryRepositoryProvider = Provider<BeneficiaryRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return BeneficiaryRepositoryImpl(firestore);
});