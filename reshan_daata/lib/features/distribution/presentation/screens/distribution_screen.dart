import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../beneficiary/domain/entities/beneficiary.dart';
import '../../domain/entities/ration_rules.dart';
import '../../domain/entities/distribution_record.dart';
import '../providers/distribution_controller.dart';

class DistributionScreen extends ConsumerStatefulWidget {
  final Beneficiary beneficiary;

  const DistributionScreen({super.key, required this.beneficiary});

  @override
  ConsumerState<DistributionScreen> createState() => _DistributionScreenState();
}

class _DistributionScreenState extends ConsumerState<DistributionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _riceController;
  late TextEditingController _wheatController;
  late TextEditingController _sugarController;

  bool _hasSugarAllotment = false;

  @override
  void initState() {
    super.initState();
    
    // Calculate the default government baseline values
    final baseline = RationRules.calculateMonthlyAllotment(
      widget.beneficiary.category, 
      widget.beneficiary.familySize,
    );

    // Initialize our text input controllers with the baseline weights
    _riceController = TextEditingController(text: baseline.riceKg.toStringAsFixed(1));
    _wheatController = TextEditingController(text: baseline.wheatKg.toStringAsFixed(1));
    _sugarController = TextEditingController(text: baseline.sugarKg.toStringAsFixed(1));

    _hasSugarAllotment = baseline.sugarKg > 0;
  }

  @override
  void dispose() {
    _riceController.dispose();
    _wheatController.dispose();
    _sugarController.dispose();
    super.dispose();
  }

  void _submitDistribution() {
    if (!_formKey.currentState!.validate()) return;

    final authState = ref.read(authControllerProvider);
    final String shopId = authState is AuthSuccess ? authState.user.shopId : 'unknown';

    // Safely parse user text modifications, falling back to 0.0 if empty or cleared
    final double finalRice = double.tryParse(_riceController.text.trim()) ?? 0.0;
    final double finalWheat = double.tryParse(_wheatController.text.trim()) ?? 0.0;
    final double finalSugar = double.tryParse(_sugarController.text.trim()) ?? 0.0;

    final record = DistributionRecord(
      id: '', 
      shopId: shopId,
      beneficiaryId: widget.beneficiary.id,
      beneficiaryName: widget.beneficiary.name,
      rationCardNumber: widget.beneficiary.rationCardNumber,
      riceDistributed: finalRice,
      wheatDistributed: finalWheat,
      sugarDistributed: finalSugar,
      distributedAt: DateTime.now(),
    );

    ref.read(distributionControllerProvider.notifier).confirmDistribution(record);
  }

  @override
  Widget build(BuildContext context) {
    final eligibilityAsync = ref.watch(eligibilityCheckProvider(widget.beneficiary.id));
    final isSaving = ref.watch(distributionControllerProvider) is DistributionLoading;
    final currentMonthStr = DateFormat('MMMM yyyy').format(DateTime.now());

    ref.listen<DistributionActionState>(distributionControllerProvider, (prev, next) {
      if (next is DistributionSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rations Distributed Successfully!'), backgroundColor: Colors.green),
        );
        ref.read(distributionControllerProvider.notifier).resetState();
        context.go('/dashboard');
      } else if (next is DistributionError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message), backgroundColor: Colors.redAccent),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Adjust & Issue Quota', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: eligibilityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        data: (hasAlreadyReceived) {
          if (hasAlreadyReceived) {
            return _buildExhaustedWarning(currentMonthStr);
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInfoCard(),
                  const SizedBox(height: 24),
                  
                  const Text(
                    'Modify Weights if Necessary:',
                    style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),

                  // Editable Item Fields
                  _buildEditableQuotaField(
                    label: 'Rice Quantity (KG)',
                    controller: _riceController,
                    color: Colors.blueAccent,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildEditableQuotaField(
                    label: 'Wheat Quantity (KG)',
                    controller: _wheatController,
                    color: Colors.orangeAccent,
                  ),
                  
                  if (_hasSugarAllotment) ...[
                    const SizedBox(height: 16),
                    _buildEditableQuotaField(
                      label: 'Sugar Quantity (KG)',
                      controller: _sugarController,
                      color: Colors.pinkAccent,
                    ),
                  ],
                  
                  const SizedBox(height: 40),

                  ElevatedButton(
                    onPressed: isSaving ? null : _submitDistribution,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isSaving
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Confirm Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditableQuotaField({
    required String label,
    required TextEditingController controller,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                filled: true,
                fillColor: Colors.black38,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return null;
                if (double.tryParse(val.trim()) == null) return 'Enter a number';
                return null;
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              // Sets amount to 0.0 to effectively drop the commodity from transmission
              controller.text = '0.0';
            },
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Remove Commodity',
          )
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.beneficiary.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text(widget.beneficiary.category.displayName, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),
          Text('Card Reference: ${widget.beneficiary.rationCardNumber}', style: const TextStyle(color: Colors.white70)),
          Text('Family Base Size: ${widget.beneficiary.familySize} Members', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildExhaustedWarning(String month) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 64),
            const SizedBox(height: 16),
            Text('Distribution Locked', style: const TextStyle(color: Colors.redAccent, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Rations for $month have already been recorded for this profile inside the historical records ledger.',
              style: const TextStyle(color: Colors.white70, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}