import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/stock_entry.dart';

class StockEntryModel extends StockEntry {
  const StockEntryModel({
    required super.id,
    required super.shopId,
    required super.itemName,
    required super.quantityInKg,
    required super.receivedAt,
  });

  // Convert from Firestore Document to our Dart Model
  factory StockEntryModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StockEntryModel(
      id: doc.id,
      shopId: data['shopId'] ?? '',
      itemName: data['itemName'] ?? '',
      quantityInKg: (data['quantityInKg'] as num?)?.toDouble() ?? 0.0,
      receivedAt: (data['receivedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert from our Dart Model back to Firestore JSON
  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'itemName': itemName,
      'quantityInKg': quantityInKg,
      'receivedAt': Timestamp.fromDate(receivedAt),
    };
  }

  // Bridge from the pure Domain Entity to the Data Model
  factory StockEntryModel.fromEntity(StockEntry entity) {
    return StockEntryModel(
      id: entity.id,
      shopId: entity.shopId,
      itemName: entity.itemName,
      quantityInKg: entity.quantityInKg,
      receivedAt: entity.receivedAt,
    );
  }
}