import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workworld/core/utils/debouncer.dart';
import 'package:workworld/features/presence/data/presence_repository_impl.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/presence/domain/presence_repository.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';

part 'presence_notifier.g.dart';

@riverpod
PresenceRepository presenceRepository(Ref ref) => PresenceRepositoryImpl(
      firestore: ref.watch(firestoreProvider),
    );

/// 특정 스페이스의 전체 멤버 presence 스트림
@riverpod
Stream<List<MemberPresence>> membersPresence(
  Ref ref,
  String spaceId,
) {
  return ref.watch(presenceRepositoryProvider).watchMembers(spaceId);
}

@riverpod
class PresenceNotifier extends _$PresenceNotifier {
  final _positionDebouncer = Debouncer(milliseconds: 300);

  @override
  void build() {}

  /// 본인 캐릭터 이동(드래그 또는 탭) — 300ms debounce로 Firestore write.
  /// 위치는 격자 셀 인덱스([col], [row]) 정수.
  /// [currentZoneId]는 도착 위치가 속한 Zone의 id 또는 null.
  /// [newStatus]가 있으면 같은 write에 status도 함께 갱신.
  void moveTo({
    required String spaceId,
    required String uid,
    required int col,
    required int row,
    required String? currentZoneId,
    MemberStatus? newStatus,
  }) {
    _positionDebouncer.run(() {
      ref.read(presenceRepositoryProvider).updatePosition(
            spaceId: spaceId,
            uid: uid,
            col: col,
            row: row,
            currentZoneId: currentZoneId,
            newStatus: newStatus,
          );
    });
  }

  Future<void> changeStatus({
    required String spaceId,
    required String uid,
    required MemberStatus status,
    String? statusMessage,
  }) async {
    await ref.read(presenceRepositoryProvider).updateStatus(
          spaceId: spaceId,
          uid: uid,
          status: status,
          statusMessage: statusMessage,
        );
  }

  Future<void> setOnline(String spaceId, String uid) async {
    await ref.read(presenceRepositoryProvider).setOnlineStatus(
          spaceId: spaceId,
          uid: uid,
          isOnline: true,
        );
  }

  Future<void> setOffline(String spaceId, String uid) async {
    await ref.read(presenceRepositoryProvider).setOnlineStatus(
          spaceId: spaceId,
          uid: uid,
          isOnline: false,
        );
  }
}
