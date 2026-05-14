import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:workworld/core/errors/failure.dart';
import 'package:fpdart/fpdart.dart';

extension DocumentSnapshotX on DocumentSnapshot {
  /// 문서가 존재하고 데이터가 있을 때만 T를 반환
  Either<FirestoreFailure, Map<String, dynamic>> toEither() {
    if (!exists || data() == null) {
      return left(const FirestoreFailure('문서를 찾을 수 없습니다.'));
    }
    return right(data() as Map<String, dynamic>);
  }
}

extension FirestoreX on FirebaseFirestore {
  /// Firestore 작업을 Either로 감싸는 헬퍼
  Future<Either<FirestoreFailure, T>> runCatching<T>(
    Future<T> Function() action,
  ) async {
    try {
      return right(await action());
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? 'Firestore 오류'));
    } catch (e) {
      return left(FirestoreFailure(e.toString()));
    }
  }
}
