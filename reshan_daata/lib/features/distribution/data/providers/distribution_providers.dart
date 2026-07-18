import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../domain/repositories/distribution_repository.dart';
import '../repositories/distribution_repository_impl.dart';

/// Injects the concrete distribution database engine globally
final distributionRepositoryProvider = Provider<DistributionRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return DistributionRepositoryImpl(firestore);
});