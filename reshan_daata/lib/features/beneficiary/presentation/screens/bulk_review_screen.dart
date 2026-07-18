import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/beneficiary.dart';
import '../providers/beneficiary_controller.dart';

class BulkReviewScreen extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> scannedRecords;

  const BulkReviewScreen({super.key, required this.scannedRecords});

  @override
  ConsumerState<BulkReviewScreen> createState() => _BulkReviewScreenState();
}

class _BulkReviewScreenState extends ConsumerState<BulkReviewScreen> {
  late List<Map<String, dynamic>> _editableRecords;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _editableRecords = List<Map<String, dynamic>>.from(
      widget.scannedRecords.map((record) => Map<String, dynamic>.from(record))
    );
  }

  void _removeRecord(int index) {
    setState(() {
      _editableRecords.removeAt(index);
    });
  }

  Future<void> _saveAll() async {
    // If they deleted everything, just go back
    if (_editableRecords.isEmpty) {
      context.pop();
      return;
    }

    setState(() => _isSaving = true);

    final controller = ref.read(beneficiaryControllerProvider.notifier);
    int successCount = 0;

    for (var recordData in _editableRecords) {
      // Skip empty names to prevent junk data
      if (recordData['name'].toString().trim().isEmpty) continue;
      
      // Safely handle family size conversions
      int finalSize = 1;
      if (recordData['familySize'] is int) {
        finalSize = recordData['familySize'];
      } else if (recordData['familySize'] is String) {
        finalSize = int.tryParse(recordData['familySize']) ?? 1;
      }

      final newBeneficiary = Beneficiary(
        id: '', 
        shopId: recordData['shopId'],
        name: recordData['name'].toString().trim(),
        rationCardNumber: recordData['rationCardNumber'].toString().toUpperCase(),
        phoneNumber: recordData['phoneNumber'].toString().trim(),
        familySize: finalSize,
        category: recordData['category'],
        createdAt: DateTime.now(),
      );

      await controller.addBeneficiary(newBeneficiary);
      successCount++;
    }

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully saved $successCount beneficiaries!'),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/dashboard'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Review ${_editableRecords.length} Records', style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!_isSaving && _editableRecords.isNotEmpty)
            TextButton.icon(
              onPressed: _saveAll,
              icon: const Icon(Icons.check, color: Colors.greenAccent),
              label: const Text('Save All', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: _isSaving
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.blueAccent),
                  SizedBox(height: 16),
                  Text('Saving to database...', style: TextStyle(color: Colors.white54)),
                ],
              ),
            )
          : _editableRecords.isEmpty 
              ? const Center(
                  child: Text(
                    'No records left to review.',
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _editableRecords.length,
                  itemBuilder: (context, index) {
                    final record = _editableRecords[index];
                    
                    return Card(
                      color: Colors.white10,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row 1: Ration Card Number and Remove Button
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue: record['rationCardNumber'],
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                      labelText: 'Ration Card Number',
                                      labelStyle: const TextStyle(color: Colors.white54),
                                      filled: true,
                                      fillColor: Colors.black45,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                    ),
                                    onChanged: (val) => _editableRecords[index]['rationCardNumber'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => _removeRecord(index),
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  tooltip: 'Remove Record',
                                )
                              ],
                            ),
                            const SizedBox(height: 8),
                            
                            // Row 2: Head Name & Category Dropdown
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    initialValue: record['name'],
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Head Name (Required)',
                                      labelStyle: const TextStyle(color: Colors.redAccent),
                                      filled: true,
                                      fillColor: Colors.black45,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                    ),
                                    onChanged: (val) => _editableRecords[index]['name'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: StatefulBuilder(
                                    builder: (context, setInnerState) {
                                      return DropdownButtonFormField<RationCategory>(
                                        value: record['category'],
                                        dropdownColor: Colors.grey[900],
                                        isExpanded: true, // Prevents text overflow inside the dropdown
                                        style: const TextStyle(color: Colors.white, fontSize: 13),
                                        decoration: InputDecoration(
                                          labelText: 'Category',
                                          labelStyle: const TextStyle(color: Colors.white54),
                                          filled: true,
                                          fillColor: Colors.black45,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                        ),
                                        items: RationCategory.values
                                            .map((cat) => DropdownMenuItem(
                                                  value: cat,
                                                  child: Text(cat.displayName, overflow: TextOverflow.ellipsis),
                                                ))
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setInnerState(() => _editableRecords[index]['category'] = val);
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Row 3: Phone Number & Family Size
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    initialValue: record['phoneNumber'],
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Phone Number',
                                      labelStyle: const TextStyle(color: Colors.white54),
                                      filled: true,
                                      fillColor: Colors.black45,
                                      counterText: '',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                    ),
                                    onChanged: (val) => _editableRecords[index]['phoneNumber'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextFormField(
                                    initialValue: record['familySize'].toString(),
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Size',
                                      labelStyle: const TextStyle(color: Colors.white54),
                                      filled: true,
                                      fillColor: Colors.black45,
                                      counterText: '',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                    ),
                                    onChanged: (val) => _editableRecords[index]['familySize'] = val,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}