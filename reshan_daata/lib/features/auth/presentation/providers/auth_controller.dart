import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/shop_owner.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_providers.dart';

// --- STATE DEFINITIONS ---

/// Represents the various states of our Authentication flow.
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthCodeSent extends AuthState {
  final String verificationId;
  AuthCodeSent(this.verificationId);
}

class AuthSuccess extends AuthState {
  final ShopOwner user;
  AuthSuccess(this.user);
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

// --- STATE CONTROLLER ---

/// The controller responsible for bridging the UI and the Auth Repository.
class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(AuthInitial());

  /// Step 1: Send the OTP to the user's phone
  Future<void> sendOtp(String phoneNumber) async {
    state = AuthLoading();
    
    // Add country code if it's missing (Standardizing for India)
    final formattedPhone = phoneNumber.startsWith('+91') 
        ? phoneNumber 
        : '+91$phoneNumber';

    final result = await _repository.sendOTP(formattedPhone);

    // Using the 'fold' method from fpdart to handle Either (Left = Error, Right = Success)
    result.fold(
      (failure) => state = AuthError(failure.message),
      (verificationId) => state = AuthCodeSent(verificationId),
    );
  }

  /// Step 2: Verify the OTP entered by the user
  Future<void> verifyOtp(String verificationId, String smsCode) async {
    state = AuthLoading();

    final result = await _repository.verifyOTP(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    result.fold(
      (failure) => state = AuthError(failure.message),
      (user) => state = AuthSuccess(user),
    );
  }

  /// Resets the controller back to the initial state (useful if the user presses 'Back')
  void reset() {
    state = AuthInitial();
  }
}

// --- PROVIDER ---

/// Exposes the AuthController to the UI.
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  // We read the repository provider we created in Step 2.7
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository);
});