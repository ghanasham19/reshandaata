import 'package:equatable/equatable.dart';

class DistributionRecord extends Equatable {
  final String id; // Firestore auto-ID
  final String shopId; // Multi-tenancy isolation
  final String beneficiaryId; // Links back to the family
  final String beneficiaryName; // Saved here for easy receipt viewing
  final String rationCardNumber;
  final double riceDistributed;
  final double wheatDistributed;
  final double sugarDistributed;
  final DateTime distributedAt;

  const DistributionRecord({
    required this.id,
    required this.shopId,
    required this.beneficiaryId,
    required this.beneficiaryName,
    required this.rationCardNumber,
    required this.riceDistributed,
    required this.wheatDistributed,
    required this.sugarDistributed,
    required this.distributedAt,
  });

  @override
  List<Object?> get props => [
        id,
        shopId,
        beneficiaryId,
        beneficiaryName,
        rationCardNumber,
        riceDistributed,
        wheatDistributed,
        sugarDistributed,
        distributedAt,
      ];
}