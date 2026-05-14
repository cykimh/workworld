import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workworld/features/space/data/space_repository_impl.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/domain/space_repository.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';

part 'space_notifier.g.dart';

@riverpod
SpaceRepository spaceRepository(Ref ref) => SpaceRepositoryImpl(
      firestore: ref.watch(firestoreProvider),
      storage: ref.watch(firebaseStorageProvider),
    );

/// 특정 스페이스의 실시간 변경을 구독.
/// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
@riverpod
Stream<SpaceEntity> spaceStream(Ref ref, String spaceId) {
  return ref.watch(spaceRepositoryProvider).watchSpace(spaceId);
}

/// 사용자가 가입한 모든 스페이스 스트림.
/// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
/// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
@riverpod
Stream<List<SpaceEntity>> userSpacesStream(Ref ref, String uid) {
  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection('users')
      .doc(uid)
      .snapshots()
      .asyncMap((doc) async {
    final ids = List<String>.from(
      (doc.data()?['spaceIds'] as List?) ?? const [],
    );
    if (ids.isEmpty) return <SpaceEntity>[];
    final snap = await firestore
        .collection('spaces')
        .where(FieldPath.documentId, whereIn: ids)
        .get();
    return snap.docs.map((d) => SpaceEntity.fromMap(d.data())).toList();
  });
}

@riverpod
class SpaceNotifier extends _$SpaceNotifier {
  @override
  AsyncValue<SpaceEntity?> build() => const AsyncValue.data(null);

  Future<SpaceEntity?> createSpace({
    required String name,
    required String adminUid,
    File? mapImageFile,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref.read(spaceRepositoryProvider).createSpace(
          name: name,
          adminUid: adminUid,
          mapImageFile: mapImageFile,
        );
    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return null;
      },
      (space) {
        state = AsyncValue.data(space);
        return space;
      },
    );
  }

  Future<SpaceEntity?> joinByCode(String inviteCode, String uid) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(spaceRepositoryProvider)
        .joinSpaceByCode(inviteCode: inviteCode, uid: uid);
    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return null;
      },
      (space) {
        state = AsyncValue.data(space);
        return space;
      },
    );
  }

  Future<bool> updateGrid({
    required String spaceId,
    required GridConfig grid,
  }) async {
    final result = await ref
        .read(spaceRepositoryProvider)
        .updateGrid(spaceId: spaceId, grid: grid);
    return result.isRight();
  }

  Future<bool> updateWorkHours({
    required String spaceId,
    required WorkHours workHours,
  }) async {
    final result = await ref
        .read(spaceRepositoryProvider)
        .updateWorkHours(spaceId: spaceId, workHours: workHours);
    return result.isRight();
  }

  /// 초대코드 재발급. 성공 시 새 코드, 실패 시 null.
  Future<String?> rotateInviteCode(String spaceId) async {
    final result =
        await ref.read(spaceRepositoryProvider).regenerateInviteCode(spaceId);
    return result.fold((_) => null, (code) => code);
  }

  /// 구역 리스트 업데이트.
  Future<bool> updateZones({
    required String spaceId,
    required List<SpaceZone> zones,
  }) async {
    final result = await ref
        .read(spaceRepositoryProvider)
        .updateZones(spaceId: spaceId, zones: zones);
    return result.isRight();
  }
}
