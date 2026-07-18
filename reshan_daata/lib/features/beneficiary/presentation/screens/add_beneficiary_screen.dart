import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/beneficiary.dart';
import '../providers/beneficiary_controller.dart';

class AddBeneficiaryScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;

  const AddBeneficiaryScreen({super.key, this.initialData});

  @override
  ConsumerState<AddBeneficiaryScreen> createState() => _AddBeneficiaryScreenState();
}

class _AddBeneficiaryScreenState extends ConsumerState<AddBeneficiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  
  var _nameController = TextEditingController();
  var _cardNumberController = TextEditingController();
  var _phoneController = TextEditingController();
  var _familySizeController = TextEditingController(text: '1');
  
  RationCategory _selectedCategory = RationCategory.phh;
@override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialData?['name'] ?? '');
    _cardNumberController = TextEditingController(text: widget.initialData?['rationCardNumber'] ?? '');
    _phoneController = TextEditingController(text: widget.initialData?['phoneNumber'] ?? '');
    _familySizeController = TextEditingController(
      text: widget.initialData != null ? widget.initialData!['familySize'].toString() : '1'
    );
    
    if (widget.initialData != null && widget.initialData!['category'] != null) {
      _selectedCategory = widget.initialData!['category'];
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _phoneController.dispose();
    _familySizeController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    // Securely fetch shopId
    final authState = ref.read(authControllerProvider);
    final String shopId = authState is AuthSuccess ? authState.user.shopId : 'unknown';

    final newBeneficiary = Beneficiary(
      id: '', // Firestore will auto-generate this
      shopId: shopId,
      name: _nameController.text.trim(),
      rationCardNumber: _cardNumberController.text.trim().toUpperCase(),
      phoneNumber: _phoneController.text.trim(),
      familySize: int.parse(_familySizeController.text.trim()),
      category: _selectedCategory,
      createdAt: DateTime.now(),
    );

    // Trigger the controller
    ref.read(beneficiaryControllerProvider.notifier).addBeneficiary(newBeneficiary);
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(beneficiaryControllerProvider);

    // Listen for success or error side effects
    ref.listen<BeneficiaryActionState>(beneficiaryControllerProvider, (previous, next) {
      if (next is BeneficiaryActionSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Beneficiary Saved Successfully!'), backgroundColor: Colors.green),
        );
        // Reset the state so future forms start clean, then close the page
        ref.read(beneficiaryControllerProvider.notifier).resetState();
        context.pop(); 
      } else if (next is BeneficiaryActionError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message), backgroundColor: Colors.redAccent),
        );
      }
    });

    final isLoading = actionState is BeneficiaryActionLoading;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Register Beneficiary', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _nameController,
                label: 'Family Head Name',
                icon: Icons.person,
                validator: (val) => val != null && val.isNotEmpty ? null : 'Required',
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _cardNumberController,
                label: 'Ration Card Number',
                icon: Icons.credit_card,
                validator: (val) => val != null && val.length > 5 ? null : 'Enter valid card number',
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: (val) => val != null && val.length == 10 ? null : 'Enter 10-digit number',
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _buildTextField(
                      controller: _familySizeController,
                      label: 'Size',
                      icon: Icons.group,
                      keyboardType: TextInputType.number,
                      validator: (val) => val != null && int.tryParse(val) != null ? null : 'Invalid',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<RationCategory>(
                      value: _selectedCategory,
                      dropdownColor: Colors.grey[900],
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Card Category',
                        labelStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: RationCategory.values
                          .where((c) => c != RationCategory.unspecified)
                          .map((category) => DropdownMenuItem(
                                value: category,
                                child: Text(category.displayName),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCategory = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Beneficiary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white54),
        filled: true,
        fillColor: Colors.white10,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}