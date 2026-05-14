import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fpdart/fpdart.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/auth/domain/user_entity.dart';
import 'package:workworld/features/character/domain/character_config.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/domain/space_repository.dart';
import 'package:uuid/uuid.dart';

class SpaceRepositoryImpl implements SpaceRepository {
  SpaceRepositoryImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  })  : _firestore = firestore,
        _storage = storage;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  @override
  Future<Either<Failure, SpaceEntity>> createSpace({
    required String name,
    required String adminUid,
    File? mapImageFile,
  }) async {
    try {
      final spaceId = _uuid.v4();
      final inviteCode = _uuid.v4().substring(0, 6).toUpperCase();
      String? mapImageUrl;

      if (mapImageFile != null) {
        mapImageUrl = await _uploadMapImage(
          spaceId: spaceId,
          file: mapImageFile,
        );
      }

      final space = SpaceEntity(
        id: spaceId,
        name: name,
        adminUid: adminUid,
        inviteCode: inviteCode,
        mapImageUrl: mapImageUrl,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .set(space.toMap());

      // 어드민을 members 서브컬렉션에 추가 (presence 초기화 포함)
      final presence = await _buildMemberPresence(adminUid, space.grid);
      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .collection('members')
          .doc(adminUid)
          .set({...presence.toMap(), 'role': 'admin', 'joinedAt': FieldValue.serverTimestamp()});

      // users 문서에 spaceId 추가
      await _firestore.collection('users').doc(adminUid).update({
        'spaceIds': FieldValue.arrayUnion([spaceId]),
      });

      return right(space);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SpaceEntity>> joinSpaceByCode({
    required String inviteCode,
    required String uid,
  }) async {
    try {
      final query = await _firestore
          .collection('spaces')
          .where('inviteCode', isEqualTo: inviteCode)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return left(const FirestoreFailure('유효하지 않은 초대 코드입니다.'));
      }

      final doc = query.docs.first;
      final space = SpaceEntity.fromMap(doc.data());

      final presence = await _buildMemberPresence(uid, space.grid);
      await _firestore
          .collection('spaces')
          .doc(space.id)
          .collection('members')
          .doc(uid)
          .set({...presence.toMap(), 'role': 'member', 'joinedAt': FieldValue.serverTimestamp()});

      await _firestore.collection('users').doc(uid).update({
        'spaceIds': FieldValue.arrayUnion([space.id]),
      });

      return right(space);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SpaceEntity>> getSpace(String spaceId) async {
    try {
      final doc =
          await _firestore.collection('spaces').doc(spaceId).get();
      if (!doc.exists) {
        return left(const FirestoreFailure('스페이스를 찾을 수 없습니다.'));
      }
      return right(SpaceEntity.fromMap(doc.data()!));
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Stream<SpaceEntity> watchSpace(String spaceId) {
    return _firestore
        .collection('spaces')
        .doc(spaceId)
        .snapshots()
        .map((doc) => SpaceEntity.fromMap(doc.data()!));
  }

  @override
  Future<Either<Failure, Unit>> updateMapImage({
    required String spaceId,
    required File imageFile,
  }) async {
    try {
      final url =
          await _uploadMapImage(spaceId: spaceId, file: imageFile);
      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .update({'mapImageUrl': url});
      return right(unit);
    } catch (e) {
      return left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateGrid({
    required String spaceId,
    required GridConfig grid,
  }) async {
    try {
      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .update({'grid': grid.toMap()});
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateWorkHours({
    required String spaceId,
    required WorkHours workHours,
  }) async {
    try {
      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .update({'workHours': workHours.toMap()});
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> regenerateInviteCode(String spaceId) async {
    try {
      final code = _uuid.v4().substring(0, 6).toUpperCase();
      await _firestore
          .collection('spaces')
          .doc(spaceId)
          .update({'inviteCode': code});
      return right(code);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateZones({
    required String spaceId,
    required List<SpaceZone> zones,
  }) async {
    try {
      await _firestore.collection('spaces').doc(spaceId).update({
        'zones': zones.map((z) => z.toMap()).toList(),
      });
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  Future<MemberPresence> _buildMemberPresence(
    String uid,
    GridConfig grid,
  ) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final user = userDoc.exists ? UserEntity.fromMap(userDoc.data()!) : null;
    return MemberPresence(
      uid: uid,
      displayName: user?.displayName ?? '이름 없음',
      jobTitle: user?.jobTitle,
      characterConfig: user?.characterConfig != null
          ? CharacterConfig.fromMap(user!.characterConfig)
          : CharacterConfig.defaults,
      status: MemberStatus.atDesk,
      col: grid.cols ~/ 2,
      row: grid.rows ~/ 2,
      isOnline: true,
      lastSeen: DateTime.now(),
    );
  }

  Future<String> _uploadMapImage({
    required String spaceId,
    required File file,
  }) async {
    final ref =
        _storage.ref('spaces/$spaceId/map.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
