import 'package:fpdart/fpdart.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';

abstract interface class PresenceRepository {
  /// 스페이스의 전체 멤버 presence 스트림
  Stream<List<MemberPresence>> watchMembers(String spaceId);

  /// 본인 위치 업데이트 (드래그 후 debounce 300ms).
  /// 위치는 격자 셀 인덱스([col], [row]) 정수.
  /// [currentZoneId]는 도착 셀이 속한 Zone의 id 또는 null(Zone 밖).
  /// [newStatus]를 전달하면 같은 write에 status도 함께 갱신 — Zone→Status
  /// 자동 매핑 시 사용.
  Future<Either<Failure, Unit>> updatePosition({
    required String spaceId,
    required String uid,
    required int col,
    required int row,
    required String? currentZoneId,
    MemberStatus? newStatus,
  });

  /// 본인 상태 변경
  Future<Either<Failure, Unit>> updateStatus({
    required String spaceId,
    required String uid,
    required MemberStatus status,
    String? statusMessage,
  });

  /// 온라인/오프라인 상태 업데이트
  Future<Either<Failure, Unit>> setOnlineStatus({
    required String spaceId,
    required String uid,
    required bool isOnline,
  });

  /// 처음 스페이스 입장 시 presence 문서 초기화
  Future<Either<Failure, Unit>> initMemberPresence({
    required String spaceId,
    required MemberPresence presence,
  });
}
