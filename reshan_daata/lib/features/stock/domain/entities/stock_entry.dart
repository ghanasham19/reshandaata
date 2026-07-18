import 'package:equatable/equatable.dart';

class StockEntry extends Equatable {
  final String id; // Firestore document ID
  final String shopId;
  final String itemName; // e.g., 'Rice', 'Wheat', 'Sugar'
  final double quantityInKg;
  final DateTime receivedAt;

  const StockEntry({
    required this.id,
    required this.shopId,
    required this.itemName,
    required this.quantityInKg,
    required this.receivedAt,
  });

  @override
  List<Object?> get props => [id, shopId, itemName, quantityInKg, receivedAt];

  // Convert to JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'itemName': itemName,
      'quantityInKg': quantityInKg,
      'receivedAt': receivedAt.toIso8601String(),
    };
  }

  // Convert from Firestore JSON back to Dart Object
  factory StockEntry.fromMap(Map<String, dynamic> map, String docId) {
    return StockEntry(
      id: docId,
      shopId: map['shopId'] ?? '',
      itemName: map['itemName'] ?? '',
      quantityInKg: (map['quantityInKg'] as num?)?.toDouble() ?? 0.0,
      receivedAt: DateTime.parse(map['receivedAt']),
    );
  }

  get batchNumber => null;
}