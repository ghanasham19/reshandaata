import 'package:equatable/equatable.dart';

/// The core domain entity representing a Ration Shop Owner.
/// This lives in the Domain layer and has ZERO dependencies on Firebase or UI.
class ShopOwner extends Equatable {
  final String id; // The Firebase Auth UID
  final String phoneNumber;
  final String shopId; // Critical for Multi-Tenancy (Isolating databases)
  final String shopName;
  final bool isActive; // Allows us to disable accounts remotely if subscriptions expire

  const ShopOwner({
    required this.id,
    required this.phoneNumber,
    required this.shopId,
    required this.shopName,
    this.isActive = true,
  });

  /// The copyWith method is a standard practice for immutable state management.
  /// It allows us to update specific fields without recreating the whole object manually.
  ShopOwner copyWith({
    String? id,
    String? phoneNumber,
    String? shopId,
    String? shopName,
    bool? isActive,
  }) {
    return ShopOwner(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, phoneNumber, shopId, shopName, isActive];
}