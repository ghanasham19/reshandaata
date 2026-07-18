import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../distribution/domain/entities/distribution_record.dart';
import '../../../distribution/presentation/providers/distribution_controller.dart';
import '../../domain/entities/beneficiary.dart';
import '../providers/beneficiary_controller.dart';

class BeneficiaryListScreen extends ConsumerWidget {
  const BeneficiaryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final String shopId = authState is AuthSuccess ? authState.user.shopId : 'unknown';

    // Core Data Streams
    final beneficiariesAsync = ref.watch(beneficiariesStreamProvider(shopId));
    final distributionsAsync = ref.watch(shopDistributionsStreamProvider(shopId));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('Ration Registry Dashboard', style: TextStyle(color: Colors.white)),
          actions: [
            IconButton(
              icon: const Icon(Icons.document_scanner, color: Colors.blueAccent),
              tooltip: 'Digitize Old Ledger',
              onPressed: () => context.pushNamed('beneficiary_scanner'),
            ),
            // IconButton(
            //   icon: const Icon(Icons.logout, color: Colors.white54),
            //   onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            // )
            IconButton(
  icon: const Icon(Icons.inventory, color: Colors.orangeAccent),
  tooltip: 'Admin Dashboard',
  onPressed: () => context.pushNamed('admin'),
),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.blueAccent,
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(icon: Icon(Icons.pending_actions), text: 'Pending Allocations'),
              Tab(icon: Icon(Icons.task_alt), text: 'Completed Transactions'),
            ],
          ),
        ),
        body: beneficiariesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
          error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
          data: (beneficiariesList) {
            return distributionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
              error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
              data: (distributionLogs) {
                
                // Identify which families have transactions recorded within the current calendar month
                final now = DateTime.now();
                final completedBeneficiaryIds = distributionLogs
                    .where((log) => log.distributedAt.year == now.year && log.distributedAt.month == now.month)
                    .map((log) => log.beneficiaryId)
                    .toSet();

                // Segregate the primary list into two operational subsets
                final pendingFamilies = beneficiariesList
                    .where((b) => !completedBeneficiaryIds.contains(b.id))
                    .toList();

                final completedFamilies = beneficiariesList
                    .where((b) => completedBeneficiaryIds.contains(b.id))
                    .toList();

                return TabBarView(
                  children: [
                    // Tab View 1: Pending Allocations
                    _buildAllocationList(context, pendingFamilies, isCompletedTab: false, logs: distributionLogs),
                    
                    // Tab View 2: Completed Transactions
                    _buildAllocationList(context, completedFamilies, isCompletedTab: true, logs: distributionLogs),
                  ],
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blueAccent,
          child: const Icon(Icons.person_add, color: Colors.white),
          onPressed: () => context.pushNamed('add_beneficiary'),
        ),
      ),
    );
  }

  Widget _buildAllocationList(
    BuildContext context, 
    List<Beneficiary> families, {
    required bool isCompletedTab,
    required List<DistributionRecord> logs,
  }) {
    if (families.isEmpty) {
      return Center(
        child: Text(
          isCompletedTab ? 'No allocations finalized this month.' : 'All registered families have been cleared!',
          style: const TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: families.length,
      itemBuilder: (context, index) {
        final family = families[index];
        
        // If it's the completed tab, fetch the corresponding transaction receipt details
        DistributionRecord? matchedReceipt;
        if (isCompletedTab) {
          final now = DateTime.now();
          matchedReceipt = logs.firstWhere(
            (log) => log.beneficiaryId == family.id && log.distributedAt.year == now.year && log.distributedAt.month == now.month
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isCompletedTab ? Colors.green.withOpacity(0.2) : Colors.white24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        family.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(family.category.displayName, style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Card: ${family.rationCardNumber}', style: const TextStyle(color: Colors.white54, fontSize: 14)),
                
                const Divider(color: Colors.white12, height: 20),

                if (!isCompletedTab)
                  // PENDING ACTION VIEW
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () => context.pushNamed('distribution', extra: family),
                      icon: const Icon(Icons.shopping_cart_checkout, size: 18, color: Colors.white),
                      label: const Text('Distribute', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  )
                else
                  // COMPLETED INFORMATION DISPLAY
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Disbursed Cargo Record:', style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildMiniReceiptBadge('Rice', '${matchedReceipt?.riceDistributed} kg', Colors.blueAccent),
                          const SizedBox(width: 8),
                          _buildMiniReceiptBadge('Wheat', '${matchedReceipt?.wheatDistributed} kg', Colors.orangeAccent),
                          if (matchedReceipt != null && matchedReceipt.sugarDistributed > 0) ...[
                            const SizedBox(width: 8),
                            _buildMiniReceiptBadge('Sugar', '${matchedReceipt.sugarDistributed} kg', Colors.pinkAccent),
                          ],
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMiniReceiptBadge(String commodity, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text('$commodity: $amount', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }
}