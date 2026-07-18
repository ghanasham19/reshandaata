import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/beneficiary.dart';

class BeneficiaryModel extends Beneficiary {
  const BeneficiaryModel({
    required super.id,
    required super.shopId,
    required super.name,
    required super.rationCardNumber,
    required super.phoneNumber,
    required super.familySize,
    required super.category,
    required super.createdAt,
  });

  /// Convert a Firestore DocumentSnapshot into a BeneficiaryModel instance
  factory BeneficiaryModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return BeneficiaryModel(
      id: doc.id,
      shopId: data['shopId'] ?? '',
      name: data['name'] ?? '',
      rationCardNumber: data['rationCardNumber'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      familySize: data['familySize'] ?? 1,
      category: _parseCategory(data['category']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert this model into a JSON map ready to save into Firestore
  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'name': name,
      'rationCardNumber': rationCardNumber,
      'phoneNumber': phoneNumber,
      'familySize': familySize,
      'category': category.name, // Saves enum value as string (e.g., 'aay')
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a BeneficiaryModel instance from a pure Domain Entity
  factory BeneficiaryModel.fromEntity(Beneficiary beneficiary) {
    return BeneficiaryModel(
      id: beneficiary.id,
      shopId: beneficiary.shopId,
      name: beneficiary.name,
      rationCardNumber: beneficiary.rationCardNumber,
      phoneNumber: beneficiary.phoneNumber,
      familySize: beneficiary.familySize,
      category: beneficiary.category,
      createdAt: beneficiary.createdAt,
    );
  }

  /// Helper method to safely convert string data back to our type-safe enum
  static RationCategory _parseCategory(String? categoryStr) {
    if (categoryStr == null) return RationCategory.unspecified;
    return RationCategory.values.firstWhere(
      (e) => e.name == categoryStr.toLowerCase(),
      orElse: () => RationCategory.unspecified,
    );
  }
}