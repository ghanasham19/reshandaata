import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the state to rebuild the UI when it changes (e.g., Loading -> CodeSent)
    final authState = ref.watch(authControllerProvider);

    // Listen for side effects (Errors -> Show Snackbar, Success -> Navigate)
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else if (next is AuthSuccess) {
        // Once login is successful, route to the dashboard securely
        context.goNamed('dashboard');
      }
    });

    return Scaffold(
      backgroundColor: Colors.black, // High-contrast base
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ration PDS\nManager',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 48),

              // --- DYNAMIC UI SECTION ---
              
              if (authState is AuthCodeSent) ...[
                // UI: OTP Input Phase
                const Text(
                  'Enter the 6-digit OTP',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 8),
                  textAlign: TextAlign.center,
                  decoration: _inputDecoration('OTP'),
                ),
                const SizedBox(height: 24),
                _buildButton(
                  text: 'Verify OTP',
                  isLoading: authState is AuthLoading,
                  onPressed: () {
                    final code = _otpController.text.trim();
                    if (code.length == 6) {
                      ref.read(authControllerProvider.notifier).verifyOtp(
                            authState.verificationId,
                            code,
                          );
                    }
                  },
                ),
              ] else ...[
                // UI: Phone Number Input Phase
                const Text(
                  'Enter your mobile number',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2),
                  decoration: _inputDecoration('10-digit number').copyWith(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('+91', style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildButton(
                  text: 'Send OTP',
                  isLoading: authState is AuthLoading,
                  onPressed: () {
                    final phone = _phoneController.text.trim();
                    if (phone.length == 10) {
                      ref.read(authControllerProvider.notifier).sendOtp(phone);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid 10-digit number')),
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable Input Decoration for high-contrast visibility
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white10,
      counterText: "", // Hides the max length counter
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  /// Reusable Primary Button
  Widget _buildButton({required String text, required bool isLoading, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            )
          : Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
    );
  }
}