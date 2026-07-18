import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ration_saas/features/stock/domain/entities/stock_entry.dart';
import '../providers/stock_controller.dart';
// 1. IMPORT THE INVENTORY CONTROLLER
import '../providers/inventory_controller.dart'; 

class AddStockScreen extends ConsumerStatefulWidget {
  final String shopId;
  
  const AddStockScreen({super.key, required this.shopId});

  @override
  ConsumerState<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends ConsumerState<AddStockScreen> {
  String _selectedItem = 'Rice';
  final _qtyController = TextEditingController();

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(stockControllerProvider) is StockLoading;

    ref.listen<StockActionState>(stockControllerProvider, (prev, next) {
      if (next is StockSuccess) {
        
        // 2. THE STARTUP FIX: FORCE THE MATH ENGINE TO RECALCULATE
        ref.invalidate(monthlyInventoryProvider(widget.shopId));
        
        context.pop(); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stock Added Successfully!'), backgroundColor: Colors.green)
        );
        ref.read(stockControllerProvider.notifier).resetState();
      } else if (next is StockError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message), backgroundColor: Colors.redAccent)
        );
      }
    });

    return Padding(
      padding: EdgeInsets.only(
        left: 24.0, right: 24.0, top: 24.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Log Incoming Stock', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          DropdownButtonFormField<String>(
            value: _selectedItem,
            dropdownColor: Colors.grey[800],
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Commodity', filled: true, fillColor: Colors.black45),
            items: ['Rice', 'Wheat', 'Sugar'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) => setState(() => _selectedItem = val!),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _qtyController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Quantity (KG)', filled: true, fillColor: Colors.black45),
          ),
          const SizedBox(height: 24),
          
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: isSaving ? null : () {
              final qty = double.tryParse(_qtyController.text) ?? 0.0;
              if (qty <= 0) return;
              
              ref.read(stockControllerProvider.notifier).addIncomingStock(
                StockEntry(
                  id: '', 
                  shopId: widget.shopId, 
                  itemName: _selectedItem, 
                  quantityInKg: qty, 
                  receivedAt: DateTime.now()
                )
              );
            },
            child: isSaving 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text('Save Stock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ),
    );
  }
}