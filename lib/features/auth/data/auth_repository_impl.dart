import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/auth/domain/auth_repository.dart';
import 'package:workworld/features/auth/domain/user_entity.dart';
import 'package:workworld/features/character/domain/character_config.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _auth = firebaseAuth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  // late final: 실제 Google 로그인을 시도할 때만 초기화.
  // 즉시 초기화하면 웹에서 client_id 미설정 시 앱 부팅 직후 assertion 실패.
  late final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  Future<Either<AuthFailure, UserEntity>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return left(const AuthFailure('로그인이 취소됐습니다.'));
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _auth.signInWithCredential(credential);
      final user = result.user!;
      final entity = UserEntity(
        uid: user.uid,
        email: user.email!,
        displayName:
            user.displayName ?? googleUser.displayName ?? '이름 없음',
        photoUrl: user.photoURL,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(entity.toMap(), SetOptions(merge: true));

      return right(entity);
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(e.message ?? '로그인 실패'));
    } catch (e) {
      return left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final doc = await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .get();
      return right(UserEntity.fromMap(doc.data()!));
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(e.message ?? '로그인 실패'));
    }
  }

  @override
  Future<Either<AuthFailure, UserEntity>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await result.user!.updateDisplayName(displayName);

      final entity = UserEntity(
        uid: result.user!.uid,
        email: email,
        displayName: displayName,
      );
      await _firestore
          .collection('users')
          .doc(entity.uid)
          .set(entity.toMap());
      return right(entity);
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(e.message ?? '회원가입 실패'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      return right(unit);
    } catch (e) {
      return left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> saveCharacterConfig({
    required String uid,
    required CharacterConfig config,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'characterConfig': config.toMap(),
      });
      return right(unit);
    } catch (e) {
      return left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> updateProfile({
    required String uid,
    required String displayName,
    required String? jobTitle,
    required List<String> spaceIds,
  }) async {
    try {
      final batch = _firestore.batch();
      final fields = {
        'displayName': displayName,
        'jobTitle': jobTitle,
      };
      batch.update(_firestore.collection('users').doc(uid), fields);
      for (final spaceId in spaceIds) {
        batch.update(
          _firestore
              .collection('spaces')
              .doc(spaceId)
              .collection('members')
              .doc(uid),
          fields,
        );
      }
      await batch.commit();
      return right(unit);
    } catch (e) {
      return left(AuthFailure(e.toString()));
    }
  }

  @override
  Stream<UserEntity?> watchCurrentUser() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream.value(null);
      return _firestore
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((doc) =>
              doc.exists ? UserEntity.fromMap(doc.data()!) : null);
    });
  }
}
