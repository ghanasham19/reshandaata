import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../distribution/domain/entities/distribution_record.dart';

class InventoryReport {
  final double totalRiceReceived;
  final double totalWheatReceived;
  final double totalRiceDistributed;
  final double totalWheatDistributed;
  
  final List<DistributionRecord> monthlyDistributions; 

  InventoryReport({
    required this.totalRiceReceived,
    required this.totalWheatReceived,
    required this.totalRiceDistributed,
    required this.totalWheatDistributed,
    this.monthlyDistributions = const [],
  });

  double get riceRemaining => totalRiceReceived - totalRiceDistributed;
  double get wheatRemaining => totalWheatReceived - totalWheatDistributed;
}

final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
});

// --- THE STRICTLY TYPED MATH ENGINE ---
final monthlyInventoryProvider = FutureProvider.family<InventoryReport, String>((ref, shopId) async {
  final targetDate = ref.watch(selectedMonthProvider);
  
  // 1. Calculate standard Dart DateTimes
  final startOfMonth = DateTime(targetDate.year, targetDate.month, 1);
  final endOfMonth = DateTime(targetDate.year, targetDate.month + 1, 0, 23, 59, 59);
  
  // 2. CONVERT TO FIREBASE TIMESTAMPS (The Startup Fix!)
  final startTimestamp = Timestamp.fromDate(startOfMonth);
  final endTimestamp = Timestamp.fromDate(endOfMonth);
  
  final firestore = FirebaseFirestore.instance;

  // 3. Setup Base Queries using the strict Timestamps
  final stockQuery = firestore.collection('stocks')
      .where('shopId', isEqualTo: shopId)
      .where('receivedAt', isGreaterThanOrEqualTo: startTimestamp)
      .where('receivedAt', isLessThanOrEqualTo: endTimestamp);

  final distQuery = firestore.collection('distributions')
      .where('shopId', isEqualTo: shopId)
      .where('distributedAt', isGreaterThanOrEqualTo: startTimestamp)
      .where('distributedAt', isLessThanOrEqualTo: endTimestamp);

  // 4. Execute Server-Side Math
  final riceStockSum = await stockQuery.where('itemName', isEqualTo: 'Rice').aggregate(sum('quantityInKg')).get();
  final wheatStockSum = await stockQuery.where('itemName', isEqualTo: 'Wheat').aggregate(sum('quantityInKg')).get();

  final riceDistSum = await distQuery.aggregate(sum('riceDistributed')).get();
  final wheatDistSum = await distQuery.aggregate(sum('wheatDistributed')).get();

  return InventoryReport(
    totalRiceReceived: riceStockSum.getSum('quantityInKg') ?? 0.0,
    totalWheatReceived: wheatStockSum.getSum('quantityInKg') ?? 0.0,
    totalRiceDistributed: riceDistSum.getSum('riceDistributed') ?? 0.0,
    totalWheatDistributed: wheatDistSum.getSum('wheatDistributed') ?? 0.0,
    monthlyDistributions: [], // Kept empty for dashboard performance!
  );
});