import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workworld/features/auth/data/auth_repository_impl.dart';
import 'package:workworld/features/auth/domain/auth_repository.dart';
import 'package:workworld/features/auth/domain/user_entity.dart';
import 'package:workworld/features/character/domain/character_config.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';

part 'auth_notifier.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) => AuthRepositoryImpl(
      firebaseAuth: ref.watch(firebaseAuthProvider),
      firestore: ref.watch(firestoreProvider),
    );

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AsyncValue<UserEntity?> build() => const AsyncValue.data(null);

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result =
        await ref.read(authRepositoryProvider).signInWithGoogle();
    state = result.fold(
      (failure) =>
          AsyncValue.error(failure.message, StackTrace.current),
      AsyncValue.data,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(authRepositoryProvider)
        .signInWithEmail(email: email, password: password);
    state = result.fold(
      (failure) =>
          AsyncValue.error(failure.message, StackTrace.current),
      AsyncValue.data,
    );
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    final result =
        await ref.read(authRepositoryProvider).registerWithEmail(
              email: email,
              password: password,
              displayName: displayName,
            );
    state = result.fold(
      (failure) =>
          AsyncValue.error(failure.message, StackTrace.current),
      AsyncValue.data,
    );
  }

  Future<bool> saveCharacterConfig(CharacterConfig config) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return false;
    final result = await ref
        .read(authRepositoryProvider)
        .saveCharacterConfig(uid: uid, config: config);
    return result.isRight();
  }

  Future<bool> updateProfile({
    required String displayName,
    String? jobTitle,
  }) async {
    final uid = ref.read(currentUidProvider);
    final user = ref.read(currentUserProvider).valueOrNull;
    if (uid == null || user == null) return false;
    final result =
        await ref.read(authRepositoryProvider).updateProfile(
              uid: uid,
              displayName: displayName,
              jobTitle: jobTitle,
              spaceIds: user.spaceIds,
            );
    return result.isRight();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncValue.data(null);
  }
}
