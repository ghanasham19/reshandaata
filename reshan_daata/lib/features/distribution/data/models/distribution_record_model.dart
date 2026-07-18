import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/distribution_record.dart';

class DistributionRecordModel extends DistributionRecord {
  const DistributionRecordModel({
    required super.id,
    required super.shopId,
    required super.beneficiaryId,
    required super.beneficiaryName,
    required super.rationCardNumber,
    required super.riceDistributed,
    required super.wheatDistributed,
    required super.sugarDistributed,
    required super.distributedAt,
  });

  factory DistributionRecordModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DistributionRecordModel(
      id: doc.id,
      shopId: data['shopId'] ?? '',
      beneficiaryId: data['beneficiaryId'] ?? '',
      beneficiaryName: data['beneficiaryName'] ?? 'Unknown',
      rationCardNumber: data['rationCardNumber'] ?? '',
      riceDistributed: (data['riceDistributed'] as num?)?.toDouble() ?? 0.0,
      wheatDistributed: (data['wheatDistributed'] as num?)?.toDouble() ?? 0.0,
      sugarDistributed: (data['sugarDistributed'] as num?)?.toDouble() ?? 0.0,
      distributedAt: (data['distributedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'beneficiaryId': beneficiaryId,
      'beneficiaryName': beneficiaryName,
      'rationCardNumber': rationCardNumber,
      'riceDistributed': riceDistributed,
      'wheatDistributed': wheatDistributed,
      'sugarDistributed': sugarDistributed,
      'distributedAt': Timestamp.fromDate(distributedAt),
    };
  }

  factory DistributionRecordModel.fromEntity(DistributionRecord entity) {
    return DistributionRecordModel(
      id: entity.id,
      shopId: entity.shopId,
      beneficiaryId: entity.beneficiaryId,
      beneficiaryName: entity.beneficiaryName,
      rationCardNumber: entity.rationCardNumber,
      riceDistributed: entity.riceDistributed,
      wheatDistributed: entity.wheatDistributed,
      sugarDistributed: entity.sugarDistributed,
      distributedAt: entity.distributedAt,
    );
  }
}