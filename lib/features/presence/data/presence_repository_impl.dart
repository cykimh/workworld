import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/presence/domain/presence_repository.dart';

class PresenceRepositoryImpl implements PresenceRepository {
  PresenceRepositoryImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _membersCol(String spaceId) =>
      _firestore.collection('spaces').doc(spaceId).collection('members');

  @override
  Stream<List<MemberPresence>> watchMembers(String spaceId) {
    return _membersCol(spaceId).snapshots().map(
          (snap) => snap.docs
              .map((doc) => MemberPresence.fromMap(doc.data()))
              .toList(),
        );
  }

  @override
  Future<Either<Failure, Unit>> updatePosition({
    required String spaceId,
    required String uid,
    required int col,
    required int row,
    required String? currentZoneId,
    MemberStatus? newStatus,
  }) async {
    try {
      final fields = <String, dynamic>{
        'col': col,
        'row': row,
        'currentZoneId': currentZoneId,
        'lastSeen': DateTime.now().toIso8601String(),
      };
      if (newStatus != null) {
        fields['status'] = newStatus.name;
      }
      await _membersCol(spaceId).doc(uid).update(fields);
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateStatus({
    required String spaceId,
    required String uid,
    required MemberStatus status,
    String? statusMessage,
  }) async {
    try {
      await _membersCol(spaceId).doc(uid).update({
        'status': status.name,
        'statusMessage': statusMessage,
      });
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> setOnlineStatus({
    required String spaceId,
    required String uid,
    required bool isOnline,
  }) async {
    try {
      await _membersCol(spaceId).doc(uid).update({
        'isOnline': isOnline,
        'lastSeen': DateTime.now().toIso8601String(),
      });
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> initMemberPresence({
    required String spaceId,
    required MemberPresence presence,
  }) async {
    try {
      await _membersCol(spaceId)
          .doc(presence.uid)
          .set(presence.toMap(), SetOptions(merge: true));
      return right(unit);
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }
}
