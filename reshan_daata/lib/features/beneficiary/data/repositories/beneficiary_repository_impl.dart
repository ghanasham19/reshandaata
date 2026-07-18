import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../models/beneficiary_model.dart';


class BeneficiaryRepositoryImpl implements BeneficiaryRepository {
  final FirebaseFirestore _firestore;

  BeneficiaryRepositoryImpl(this._firestore);

  /// Helper to get the specific collection reference
  CollectionReference get _beneficiariesCollection => 
      _firestore.collection('beneficiaries');

  @override
  Future<Either<Failure, Unit>> addBeneficiary(Beneficiary beneficiary) async {
    try {
      final model = BeneficiaryModel.fromEntity(beneficiary);
      
      // If an ID isn't provided, Firestore generates a unique document ID automatically
      final docRef = model.id.isEmpty 
          ? _beneficiariesCollection.doc() 
          : _beneficiariesCollection.doc(model.id);

      // Save to Firestore (works offline instantly due to Firestore caching)
      await docRef.set(model.toMap());
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<Beneficiary>>> getBeneficiaries(String shopId) {
    return _beneficiariesCollection
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map<Either<Failure, List<Beneficiary>>>((snapshot) {
          try {
            final list = snapshot.docs
                .map((doc) => BeneficiaryModel.fromDocumentSnapshot(doc))
                .toList();
            return Right(list);
          } catch (e) {
            return Left(DatabaseFailure(e.toString()));
          }
        });
  }

  @override
  Future<Either<Failure, Unit>> updateBeneficiary(Beneficiary beneficiary) async {
    try {
      final model = BeneficiaryModel.fromEntity(beneficiary);
      await _beneficiariesCollection.doc(model.id).update(model.toMap());
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Option<Beneficiary>>> searchByCardNumber({
    required String shopId,
    required String cardNumber,
  }) async {
    try {
      final querySnapshot = await _beneficiariesCollection
          .where('shopId', isEqualTo: shopId)
          .where('rationCardNumber', isEqualTo: cardNumber.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return const Right(None());
      }

      final beneficiary = BeneficiaryModel.fromDocumentSnapshot(
        querySnapshot.docs.first,
      );
      return Right(Some(beneficiary));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}