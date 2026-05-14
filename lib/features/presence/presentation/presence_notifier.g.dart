// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presence_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$presenceRepositoryHash() =>
    r'680c9d014c4efbc3c1bd00d1205f98661e1294ed';

/// See also [presenceRepository].
@ProviderFor(presenceRepository)
final presenceRepositoryProvider =
    AutoDisposeProvider<PresenceRepository>.internal(
  presenceRepository,
  name: r'presenceRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$presenceRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PresenceRepositoryRef = AutoDisposeProviderRef<PresenceRepository>;
String _$membersPresenceHash() => r'101703599caee1a2581279cf46bf3e123027f001';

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

/// 특정 스페이스의 전체 멤버 presence 스트림
///
/// Copied from [membersPresence].
@ProviderFor(membersPresence)
const membersPresenceProvider = MembersPresenceFamily();

/// 특정 스페이스의 전체 멤버 presence 스트림
///
/// Copied from [membersPresence].
class MembersPresenceFamily extends Family<AsyncValue<List<MemberPresence>>> {
  /// 특정 스페이스의 전체 멤버 presence 스트림
  ///
  /// Copied from [membersPresence].
  const MembersPresenceFamily();

  /// 특정 스페이스의 전체 멤버 presence 스트림
  ///
  /// Copied from [membersPresence].
  MembersPresenceProvider call(
    String spaceId,
  ) {
    return MembersPresenceProvider(
      spaceId,
    );
  }

  @override
  MembersPresenceProvider getProviderOverride(
    covariant MembersPresenceProvider provider,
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
  String? get name => r'membersPresenceProvider';
}

/// 특정 스페이스의 전체 멤버 presence 스트림
///
/// Copied from [membersPresence].
class MembersPresenceProvider
    extends AutoDisposeStreamProvider<List<MemberPresence>> {
  /// 특정 스페이스의 전체 멤버 presence 스트림
  ///
  /// Copied from [membersPresence].
  MembersPresenceProvider(
    String spaceId,
  ) : this._internal(
          (ref) => membersPresence(
            ref as MembersPresenceRef,
            spaceId,
          ),
          from: membersPresenceProvider,
          name: r'membersPresenceProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$membersPresenceHash,
          dependencies: MembersPresenceFamily._dependencies,
          allTransitiveDependencies:
              MembersPresenceFamily._allTransitiveDependencies,
          spaceId: spaceId,
        );

  MembersPresenceProvider._internal(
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
    Stream<List<MemberPresence>> Function(MembersPresenceRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MembersPresenceProvider._internal(
        (ref) => create(ref as MembersPresenceRef),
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
  AutoDisposeStreamProviderElement<List<MemberPresence>> createElement() {
    return _MembersPresenceProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MembersPresenceProvider && other.spaceId == spaceId;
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
mixin MembersPresenceRef on AutoDisposeStreamProviderRef<List<MemberPresence>> {
  /// The parameter `spaceId` of this provider.
  String get spaceId;
}

class _MembersPresenceProviderElement
    extends AutoDisposeStreamProviderElement<List<MemberPresence>>
    with MembersPresenceRef {
  _MembersPresenceProviderElement(super.provider);

  @override
  String get spaceId => (origin as MembersPresenceProvider).spaceId;
}

String _$presenceNotifierHash() => r'b75e700f7977ef29a15ba7ec0b9d92506cacc6c7';

/// See also [PresenceNotifier].
@ProviderFor(PresenceNotifier)
final presenceNotifierProvider =
    AutoDisposeNotifierProvider<PresenceNotifier, void>.internal(
  PresenceNotifier.new,
  name: r'presenceNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$presenceNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PresenceNotifier = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
