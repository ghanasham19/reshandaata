import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shop_owner_model.dart';

/// Abstract contract for the remote data source.
abstract class AuthRemoteDataSource {
  Future<String> sendOTP(String phoneNumber);
  Future<ShopOwnerModel> verifyOTP({required String verificationId, required String smsCode});
  Future<ShopOwnerModel?> getCurrentUser();
  Future<void> signOut();
}

/// Concrete implementation using Firebase Authentication and Firestore.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<String> sendOTP(String phoneNumber) async {
    final completer = Completer<String>();

    await firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) {
        // Handled automatically on some Android devices. We let the UI layer manage this if needed.
      },
      verificationFailed: (FirebaseAuthException e) {
        completer.completeError(Exception(e.message ?? 'Phone verification failed'));
      },
      codeSent: (String verificationId, int? resendToken) {
        completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
    );

    return completer.future;
  }

  @override
  Future<ShopOwnerModel> verifyOTP({
    required String verificationId, 
    required String smsCode
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('Authentication failed: User is null');
      }

      // Check if user exists in our Firestore database for Multi-Tenancy
      final docSnapshot = await firestore.collection('shop_owners').doc(user.uid).get();

      if (docSnapshot.exists && docSnapshot.data() != null) {
        return ShopOwnerModel.fromMap(docSnapshot.data()!, user.uid);
      } else {
        // If a new user logs in, we create a baseline document for them.
        // In a real SaaS, a super-admin might need to approve them or set their shopId.
        final newUser = ShopOwnerModel(
          id: user.uid,
          phoneNumber: user.phoneNumber ?? '',
          shopId: 'pending_setup', // They need to be assigned a shop
          shopName: 'New Shop',
          isActive: true,
        );
        
        await firestore.collection('shop_owners').doc(user.uid).set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      throw Exception('Failed to verify OTP: ${e.toString()}');
    }
  }

  @override
  Future<ShopOwnerModel?> getCurrentUser() async {
    final user = firebaseAuth.currentUser;
    if (user == null) return null;

    final docSnapshot = await firestore.collection('shop_owners').doc(user.uid).get();
    
    if (docSnapshot.exists && docSnapshot.data() != null) {
      return ShopOwnerModel.fromMap(docSnapshot.data()!, user.uid);
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }
}