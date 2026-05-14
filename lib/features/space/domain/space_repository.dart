import 'dart:io';
import 'package:fpdart/fpdart.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/space/domain/space_entity.dart';

abstract interface class SpaceRepository {
  Future<Either<Failure, SpaceEntity>> createSpace({
    required String name,
    required String adminUid,
    File? mapImageFile,
  });

  Future<Either<Failure, SpaceEntity>> joinSpaceByCode({
    required String inviteCode,
    required String uid,
  });

  Future<Either<Failure, SpaceEntity>> getSpace(String spaceId);

  Stream<SpaceEntity> watchSpace(String spaceId);

  Future<Either<Failure, Unit>> updateMapImage({
    required String spaceId,
    required File imageFile,
  });

  Future<Either<Failure, Unit>> updateGrid({
    required String spaceId,
    required GridConfig grid,
  });

  Future<Either<Failure, Unit>> updateWorkHours({
    required String spaceId,
    required WorkHours workHours,
  });

  /// 초대코드 재발급. 새 6자 코드를 반환하고 spaces/{id} 문서를 업데이트한다.
  /// 기존 코드는 무효화된다.
  Future<Either<Failure, String>> regenerateInviteCode(String spaceId);

  /// 구역 리스트를 통째로 교체한다. 추가/편집/삭제 모두 이 메소드로.
  Future<Either<Failure, Unit>> updateZones({
    required String spaceId,
    required List<SpaceZone> zones,
  });
}
