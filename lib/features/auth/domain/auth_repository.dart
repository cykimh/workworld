import 'package:fpdart/fpdart.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/auth/domain/user_entity.dart';
import 'package:workworld/features/character/domain/character_config.dart';

abstract interface class AuthRepository {
  Future<Either<AuthFailure, UserEntity>> signInWithGoogle();

  Future<Either<AuthFailure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, UserEntity>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<Either<AuthFailure, Unit>> signOut();

  Future<Either<AuthFailure, Unit>> saveCharacterConfig({
    required String uid,
    required CharacterConfig config,
  });

  /// 표시명/직급을 users + 가입한 모든 spaces/{spaceId}/members/{uid}에 한 번에 반영.
  /// MemberPresence는 displayName/jobTitle을 denormalize하므로 동기화 필요.
  Future<Either<AuthFailure, Unit>> updateProfile({
    required String uid,
    required String displayName,
    required String? jobTitle,
    required List<String> spaceIds,
  });

  Stream<UserEntity?> watchCurrentUser();
}
