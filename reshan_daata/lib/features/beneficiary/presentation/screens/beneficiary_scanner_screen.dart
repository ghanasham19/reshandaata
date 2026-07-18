import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/ocr_service.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/utils/beneficiary_ocr_parser.dart';

class BeneficiaryScannerScreen extends ConsumerStatefulWidget {
  const BeneficiaryScannerScreen({super.key});

  @override
  ConsumerState<BeneficiaryScannerScreen> createState() => _BeneficiaryScannerScreenState();
}

class _BeneficiaryScannerScreenState extends ConsumerState<BeneficiaryScannerScreen> {
  bool _isLoading = false;
  String _extractedText = '';

  Future<void> _processImage(ImageSource source) async {
    setState(() {
      _isLoading = true;
      _extractedText = ''; // Clear previous results
    });

    try {
      final ocrService = ref.read(ocrServiceProvider);
      final text = await ocrService.processImage(source);
      
      setState(() {
        _extractedText = text ?? 'Scanning cancelled or no text found.';
      });
    } catch (e) {
      setState(() {
        _extractedText = 'Error reading document: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

void _parseAndContinue() {
    if (_extractedText.isEmpty) return;
    
    final authState = ref.read(authControllerProvider);
    final String shopId = authState is AuthSuccess ? authState.user.shopId : 'unknown';
    
    // Use the new Bulk Parser which returns a List<Map>
    final List<Map<String, dynamic>> parsedDataList = 
        BeneficiaryOcrParser.parseBulkRegisterText(_extractedText, shopId);
    
    if (parsedDataList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not detect any valid Ration Card numbers in the image.')),
      );
      return;
    }

    // Pass the LIST to a new Bulk Review Screen (We will build this next!)
    context.pushNamed('bulk_review', extra: parsedDataList);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Digitize Old Record', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Capture a clear photo of the old beneficiary register or ration card.',
              style: TextStyle(color: Colors.white54, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _processImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: const Text('Camera', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _processImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library, color: Colors.white),
                    label: const Text('Gallery', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white24,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            const Text(
              'Extracted Data:',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                    : SingleChildScrollView(
                        child: SelectableText(
                          _extractedText.isEmpty ? 'Waiting for document...' : _extractedText,
                          style: TextStyle(
                            color: _extractedText.isEmpty ? Colors.white38 : Colors.white,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      ),
              ),
            ),
            
            if (_extractedText.isNotEmpty && !_isLoading) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _parseAndContinue,
                icon: const Icon(Icons.auto_awesome, color: Colors.white),
                label: const Text('Auto-Fill Beneficiary Form', style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}