import '../../domain/entities/shop_owner.dart';

/// The Data Layer model for a Shop Owner.
/// It extends the core Domain Entity and adds Firestore serialization logic.
class ShopOwnerModel extends ShopOwner {
  const ShopOwnerModel({
    required super.id,
    required super.phoneNumber,
    required super.shopId,
    required super.shopName,
    super.isActive,
  });

  /// Factory constructor to convert a Firestore document map into a [ShopOwnerModel].
  /// This safely extracts data from Firestore snapshots.
  factory ShopOwnerModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ShopOwnerModel(
      id: documentId,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      shopId: map['shopId'] as String? ?? '',
      shopName: map['shopName'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  /// Converts our [ShopOwnerModel] into a structured Map for storing or 
  /// updating documents inside Google Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'phoneNumber': phoneNumber,
      'shopId': shopId,
      'shopName': shopName,
      'isActive': isActive,
    };
  }
}