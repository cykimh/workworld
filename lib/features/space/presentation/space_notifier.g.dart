// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$spaceRepositoryHash() => r'085751ca40d392b9214c615400de6faf79da1fd3';

/// See also [spaceRepository].
@ProviderFor(spaceRepository)
final spaceRepositoryProvider = AutoDisposeProvider<SpaceRepository>.internal(
  spaceRepository,
  name: r'spaceRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$spaceRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SpaceRepositoryRef = AutoDisposeProviderRef<SpaceRepository>;
String _$spaceStreamHash() => r'686ef4b46ac9bb378b89532e52399a7e78816a03';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// 특정 스페이스의 실시간 변경을 구독.
/// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
///
/// Copied from [spaceStream].
@ProviderFor(spaceStream)
const spaceStreamProvider = SpaceStreamFamily();

/// 특정 스페이스의 실시간 변경을 구독.
/// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
///
/// Copied from [spaceStream].
class SpaceStreamFamily extends Family<AsyncValue<SpaceEntity>> {
  /// 특정 스페이스의 실시간 변경을 구독.
  /// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
  ///
  /// Copied from [spaceStream].
  const SpaceStreamFamily();

  /// 특정 스페이스의 실시간 변경을 구독.
  /// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
  ///
  /// Copied from [spaceStream].
  SpaceStreamProvider call(
    String spaceId,
  ) {
    return SpaceStreamProvider(
      spaceId,
    );
  }

  @override
  SpaceStreamProvider getProviderOverride(
    covariant SpaceStreamProvider provider,
  ) {
    return call(
      provider.spaceId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'spaceStreamProvider';
}

/// 특정 스페이스의 실시간 변경을 구독.
/// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
///
/// Copied from [spaceStream].
class SpaceStreamProvider extends AutoDisposeStreamProvider<SpaceEntity> {
  /// 특정 스페이스의 실시간 변경을 구독.
  /// 어드민이 격자/워크아워를 변경하면 모든 클라이언트에 즉시 반영.
  ///
  /// Copied from [spaceStream].
  SpaceStreamProvider(
    String spaceId,
  ) : this._internal(
          (ref) => spaceStream(
            ref as SpaceStreamRef,
            spaceId,
          ),
          from: spaceStreamProvider,
          name: r'spaceStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$spaceStreamHash,
          dependencies: SpaceStreamFamily._dependencies,
          allTransitiveDependencies:
              SpaceStreamFamily._allTransitiveDependencies,
          spaceId: spaceId,
        );

  SpaceStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.spaceId,
  }) : super.internal();

  final String spaceId;

  @override
  Override overrideWith(
    Stream<SpaceEntity> Function(SpaceStreamRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SpaceStreamProvider._internal(
        (ref) => create(ref as SpaceStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        spaceId: spaceId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<SpaceEntity> createElement() {
    return _SpaceStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SpaceStreamProvider && other.spaceId == spaceId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, spaceId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SpaceStreamRef on AutoDisposeStreamProviderRef<SpaceEntity> {
  /// The parameter `spaceId` of this provider.
  String get spaceId;
}

class _SpaceStreamProviderElement
    extends AutoDisposeStreamProviderElement<SpaceEntity> with SpaceStreamRef {
  _SpaceStreamProviderElement(super.provider);

  @override
  String get spaceId => (origin as SpaceStreamProvider).spaceId;
}

String _$userSpacesStreamHash() => r'b2ec8a435e4dedf230bbc309b899c417c58b9bc2';

/// 사용자가 가입한 모든 스페이스 스트림.
/// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
/// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
///
/// Copied from [userSpacesStream].
@ProviderFor(userSpacesStream)
const userSpacesStreamProvider = UserSpacesStreamFamily();

/// 사용자가 가입한 모든 스페이스 스트림.
/// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
/// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
///
/// Copied from [userSpacesStream].
class UserSpacesStreamFamily extends Family<AsyncValue<List<SpaceEntity>>> {
  /// 사용자가 가입한 모든 스페이스 스트림.
  /// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
  /// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
  ///
  /// Copied from [userSpacesStream].
  const UserSpacesStreamFamily();

  /// 사용자가 가입한 모든 스페이스 스트림.
  /// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
  /// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
  ///
  /// Copied from [userSpacesStream].
  UserSpacesStreamProvider call(
    String uid,
  ) {
    return UserSpacesStreamProvider(
      uid,
    );
  }

  @override
  UserSpacesStreamProvider getProviderOverride(
    covariant UserSpacesStreamProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userSpacesStreamProvider';
}

/// 사용자가 가입한 모든 스페이스 스트림.
/// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
/// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
///
/// Copied from [userSpacesStream].
class UserSpacesStreamProvider
    extends AutoDisposeStreamProvider<List<SpaceEntity>> {
  /// 사용자가 가입한 모든 스페이스 스트림.
  /// users/{uid}.spaceIds를 watch하다가 변동 시 spaces 컬렉션에서 한 번에 조회.
  /// Firestore whereIn 제한(30개)이라 일반 팀 규모는 충분.
  ///
  /// Copied from [userSpacesStream].
  UserSpacesStreamProvider(
    String uid,
  ) : this._internal(
          (ref) => userSpacesStream(
            ref as UserSpacesStreamRef,
            uid,
          ),
          from: userSpacesStreamProvider,
          name: r'userSpacesStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$userSpacesStreamHash,
          dependencies: UserSpacesStreamFamily._dependencies,
          allTransitiveDependencies:
              UserSpacesStreamFamily._allTransitiveDependencies,
          uid: uid,
        );

  UserSpacesStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(
    Stream<List<SpaceEntity>> Function(UserSpacesStreamRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UserSpacesStreamProvider._internal(
        (ref) => create(ref as UserSpacesStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<SpaceEntity>> createElement() {
    return _UserSpacesStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserSpacesStreamProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserSpacesStreamRef on AutoDisposeStreamProviderRef<List<SpaceEntity>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _UserSpacesStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<SpaceEntity>>
    with UserSpacesStreamRef {
  _UserSpacesStreamProviderElement(super.provider);

  @override
  String get uid => (origin as UserSpacesStreamProvider).uid;
}

String _$spaceNotifierHash() => r'06687ebd6065fa97e777cfbd71cfe0baed68acea';

/// See also [SpaceNotifier].
@ProviderFor(SpaceNotifier)
final spaceNotifierProvider = AutoDisposeNotifierProvider<SpaceNotifier,
    AsyncValue<SpaceEntity?>>.internal(
  SpaceNotifier.new,
  name: r'spaceNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$spaceNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SpaceNotifier = AutoDisposeNotifier<AsyncValue<SpaceEntity?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
