sealed class Failure {
  const Failure(this.message);
  final String message;
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class FirestoreFailure extends Failure {
  const FirestoreFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
