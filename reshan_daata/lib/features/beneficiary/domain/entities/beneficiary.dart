import 'package:equatable/equatable.dart';

/// Standard PDS Ration Categories in Maharashtra
enum RationCategory {
  aay, // Antyodaya Anna Yojana (Yellow Card)
  phh, // Priority Household (Orange Card)
  nphh, // Non-Priority Household (White Card)
  unspecified
}

/// Helper extension to easily convert enum to string for UI display
extension RationCategoryExtension on RationCategory {
  String get displayName {
    switch (this) {
      case RationCategory.aay:
        return 'AAY (Yellow)';
      case RationCategory.phh:
        return 'PHH (Orange)';
      case RationCategory.nphh:
        return 'NPHH (White)';
      case RationCategory.unspecified:
        return 'Unspecified';
    }
  }
}

/// The core domain entity representing a Ration Card Holder (Beneficiary).
class Beneficiary extends Equatable {
  final String id; // The Firestore Document ID
  final String shopId; // Critical for Multi-Tenancy
  final String name; // Name of the family head
  final String rationCardNumber;
  final String phoneNumber;
  final int familySize;
  final RationCategory category;
  
  // Useful for tracking when the record was added/modified
  final DateTime createdAt; 

  const Beneficiary({
    required this.id,
    required this.shopId,
    required this.name,
    required this.rationCardNumber,
    required this.phoneNumber,
    required this.familySize,
    required this.category,
    required this.createdAt,
  });

  /// copyWith allows immutable state updates
  Beneficiary copyWith({
    String? id,
    String? shopId,
    String? name,
    String? rationCardNumber,
    String? phoneNumber,
    int? familySize,
    RationCategory? category,
    DateTime? createdAt,
  }) {
    return Beneficiary(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      rationCardNumber: rationCardNumber ?? this.rationCardNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      familySize: familySize ?? this.familySize,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        shopId,
        name,
        rationCardNumber,
        phoneNumber,
        familySize,
        category,
        createdAt,
      ];
}