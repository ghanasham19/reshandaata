import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ration_saas/features/distribution/presentation/providers/distribution_controller.dart';
import 'package:ration_saas/features/stock/presentation/screens/add_stock_screen.dart';
import '../../../../core/services/report_generator_service.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/inventory_controller.dart';



// --- THE STARTUP FIX: PAGINATION PROVIDER ---
// This safely queries Firestore for only the 20 most recent distributions.
// Returning raw Maps bypasses any complex model parsing issues in the UI.
// --- THE STARTUP FIX: FIREBASE TIMESTAMP PARSING ---
final recent20DistributionsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, shopId) async {
  final targetDate = ref.watch(selectedMonthProvider);
  
  // 1. Create standard Dart DateTimes
  final startDateTime = DateTime(targetDate.year, targetDate.month, 1);
  final endDateTime = DateTime(targetDate.year, targetDate.month + 1, 0, 23, 59, 59);

  // 2. Convert them into native Firebase Timestamps!
  final startTimestamp = Timestamp.fromDate(startDateTime);
  final endTimestamp = Timestamp.fromDate(endDateTime);

  final snap = await FirebaseFirestore.instance
      .collection('distributions')
      .where('shopId', isEqualTo: shopId)
      .where('distributedAt', isGreaterThanOrEqualTo: startTimestamp) // Now matching perfectly!
      .where('distributedAt', isLessThanOrEqualTo: endTimestamp)      // Now matching perfectly!
      .orderBy('distributedAt', descending: true)
      .limit(20)
      .get();

  return snap.docs.map((doc) => doc.data()).toList();
});

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  bool _isExportingPdf = false;

  void _changeMonth(int monthOffset) {
    final current = ref.read(selectedMonthProvider);
    ref.read(selectedMonthProvider.notifier).state = DateTime(current.year, current.month + monthOffset, 1);
  }

  // --- THE STARTUP FIX: ON-DEMAND FETCHING ---
  // We only download the heavy list of all families when they actually need the PDF.
  Future<void> _handlePdfExport(InventoryReport aggregatedReport, DateTime selectedDate, String shopId) async {
    setState(() => _isExportingPdf = true);
    
    try {
      // 1. Fetch the full historical list using your existing stream provider
      final allDistributions = await ref.read(shopDistributionsStreamProvider(shopId).future);
      
      // 2. Filter it in memory for the currently selected month
      final currentMonthDistributions = allDistributions.where((d) => 
        d.distributedAt.year == selectedDate.year && 
        d.distributedAt.month == selectedDate.month
      ).toList();

      // 3. Clone the aggregated report but inject the full list for the PDF
      final completeReport = InventoryReport(
        totalRiceReceived: aggregatedReport.totalRiceReceived,
        totalWheatReceived: aggregatedReport.totalWheatReceived,
        totalRiceDistributed: aggregatedReport.totalRiceDistributed,
        totalWheatDistributed: aggregatedReport.totalWheatDistributed,
        monthlyDistributions: currentMonthDistributions,
      );

      // 4. Generate the document
      final reportService = ReportGeneratorService();
      await reportService.generateAndPrintReport(completeReport, selectedDate);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Document Generation Failed: $e'), backgroundColor: Colors.red)
      );
    } finally {
      setState(() => _isExportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final String shopId = authState is AuthSuccess ? authState.user.shopId : 'unknown';
    
    final inventoryAsync = ref.watch(monthlyInventoryProvider(shopId));
    final recentLedgerAsync = ref.watch(recent20DistributionsProvider(shopId));
    
    final selectedDate = ref.watch(selectedMonthProvider);
    final monthString = DateFormat('MMMM yyyy').format(selectedDate);
    
    final now = DateTime.now();
    final isCurrentMonth = selectedDate.year == now.year && selectedDate.month == now.month;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Admin & Inventory', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // --- MONTH SELECTOR BAR ---
          Container(
            color: Colors.white24.withOpacity(0.05),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.blueAccent, size: 30),
                  onPressed: () => _changeMonth(-1),
                ),
                Text(monthString, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: isCurrentMonth ? Colors.white24 : Colors.blueAccent, size: 30),
                  onPressed: isCurrentMonth ? null : () => _changeMonth(1),
                ),
              ],
            ),
          ),
          
          // --- MASTER CONTENT WINDOW ---
          Expanded(
            child: inventoryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
              error: (err, stack) => Center(child: Text('Data Error: $err', style: const TextStyle(color: Colors.red))),
              data: (report) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isCurrentMonth)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withOpacity(0.1), 
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.history, color: Colors.orangeAccent),
                              SizedBox(width: 8),
                              Expanded(child: Text('Viewing Historical Record. This month is archived.', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w500))),
                            ],
                          ),
                        ),
                      
                      _buildInventoryCard('Rice Inventory', report.totalRiceReceived, report.totalRiceDistributed, report.riceRemaining, Colors.blueAccent),
                      const SizedBox(height: 16),
                      _buildInventoryCard('Wheat Inventory', report.totalWheatReceived, report.totalWheatDistributed, report.wheatRemaining, Colors.orangeAccent),
                      const SizedBox(height: 24),
                      
                      // --- EXPORT PDF BUTTON ---
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white10,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.white24),
                          ),
                        ),
                        icon: _isExportingPdf 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.redAccent, strokeWidth: 2))
                            : const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                        label: Text(
                          _isExportingPdf ? 'Compiling Document...' : 'Export Document Statement', 
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        onPressed: _isExportingPdf ? null : () => _handlePdfExport(report, selectedDate, shopId),
                      ),
                      
                      const SizedBox(height: 24),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 12),
                      
                      const Text('Recent Family Ledger (Top 20)', style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      
                      // --- PAGINATED LEDGER LIST ---
                      recentLedgerAsync.when(
                        loading: () => const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator(color: Colors.white24))),
                        error: (err, stack) => Center(child: Text('Ledger Error: $err', style: const TextStyle(color: Colors.red))),
                        data: (recentDistributions) {
                          if (recentDistributions.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.0),
                              child: Text('No distribution actions recorded within this month framework.', style: TextStyle(color: Colors.white38, fontStyle: FontStyle.italic), textAlign: TextAlign.center),
                            );
                          }
                          return ListView.builder(
                            shrinkWrap: true, 
                            physics: const NeverScrollableScrollPhysics(), 
                            itemCount: recentDistributions.length,
                            itemBuilder: (context, index) {
                              final data = recentDistributions[index];
                              
                              // Safely parsing raw map data for UI
                              final name = data['beneficiaryName'] ?? 'Unknown';
                              final card = data['rationCardNumber'] ?? 'N/A';
                              final rice = (data['riceDistributed'] as num?)?.toDouble() ?? 0.0;
                              final wheat = (data['wheatDistributed'] as num?)?.toDouble() ?? 0.0;
                              // OLD CODE THAT MIGHT BE CRASHING
// NEW BULLETPROOF CODE
String dateStr = 'Unknown Date';
try {
  if (data['distributedAt'] != null) {
    if (data['distributedAt'] is Timestamp) {
      // If Firebase saved it as a Timestamp object
      dateStr = DateFormat('dd MMM yyyy').format((data['distributedAt'] as Timestamp).toDate());
    } else if (data['distributedAt'] is String) {
      // If it was saved as an ISO-8601 String
      dateStr = DateFormat('dd MMM yyyy').format(DateTime.parse(data['distributedAt']));
    }
  }
} catch (e) {
  dateStr = 'Date Error';
}
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text('Card: $card\nIssued: $dateStr', style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.3)),
                                  ),
                                  isThreeLine: true,
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('Rice: ${rice.toStringAsFixed(1)} kg', style: const TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Wheat: ${wheat.toStringAsFixed(1)} kg', style: const TextStyle(color: Colors.orangeAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isCurrentMonth 
        ? FloatingActionButton.extended(
            backgroundColor: Colors.green,
            icon: const Icon(Icons.add_box, color: Colors.white),
            label: const Text('Add Gov Stock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.grey[900],
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (ctx) => AddStockScreen(shopId: shopId),
            ),
          )
        : null,
    );
  }

  Widget _buildInventoryCard(String title, double received, double distributed, double remaining, Color themeColor) {
    final bool isLowStock = remaining < 50.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(14), border: Border.all(color: isLowStock ? Colors.redAccent : themeColor.withOpacity(0.2), width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: themeColor, fontSize: 18, fontWeight: FontWeight.bold)),
              if (isLowStock && remaining > 0)
                const Row(children: [Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 18), SizedBox(width: 4), Text('LOW RESERVES', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12))]),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          _buildStatRow('Total Received Supply', received, Colors.white),
          const SizedBox(height: 8),
          _buildStatRow('Disbursed Cargo Quantities', distributed, Colors.white70),
          const Divider(color: Colors.white12, height: 24),
          _buildStatRow('Net Remaining Balance', remaining, isLowStock ? Colors.redAccent : Colors.greenAccent, isBold: true),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, double value, Color color, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.white70, fontSize: isBold ? 15 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text('${value.toStringAsFixed(1)} KG', style: TextStyle(color: color, fontSize: isBold ? 17 : 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}