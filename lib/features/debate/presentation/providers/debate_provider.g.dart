// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debate_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$firestoreDebateRepositoryHash() =>
    r'68f2fca292a1a96ed6a984ff8001d04509edadd6';

/// See also [firestoreDebateRepository].
@ProviderFor(firestoreDebateRepository)
final firestoreDebateRepositoryProvider =
    AutoDisposeProvider<FirestoreDebateRepository>.internal(
      firestoreDebateRepository,
      name: r'firestoreDebateRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$firestoreDebateRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FirestoreDebateRepositoryRef =
    AutoDisposeProviderRef<FirestoreDebateRepository>;
String _$debateMessagesHash() => r'b941c44ee1929ad1c3a17d55164d6d4e442dd239';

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

/// See also [debateMessages].
@ProviderFor(debateMessages)
const debateMessagesProvider = DebateMessagesFamily();

/// See also [debateMessages].
class DebateMessagesFamily extends Family<AsyncValue<List<ChatMessage>>> {
  /// See also [debateMessages].
  const DebateMessagesFamily();

  /// See also [debateMessages].
  DebateMessagesProvider call(String roomId) {
    return DebateMessagesProvider(roomId);
  }

  @override
  DebateMessagesProvider getProviderOverride(
    covariant DebateMessagesProvider provider,
  ) {
    return call(provider.roomId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'debateMessagesProvider';
}

/// See also [debateMessages].
class DebateMessagesProvider
    extends AutoDisposeStreamProvider<List<ChatMessage>> {
  /// See also [debateMessages].
  DebateMessagesProvider(String roomId)
    : this._internal(
        (ref) => debateMessages(ref as DebateMessagesRef, roomId),
        from: debateMessagesProvider,
        name: r'debateMessagesProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$debateMessagesHash,
        dependencies: DebateMessagesFamily._dependencies,
        allTransitiveDependencies:
            DebateMessagesFamily._allTransitiveDependencies,
        roomId: roomId,
      );

  DebateMessagesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.roomId,
  }) : super.internal();

  final String roomId;

  @override
  Override overrideWith(
    Stream<List<ChatMessage>> Function(DebateMessagesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DebateMessagesProvider._internal(
        (ref) => create(ref as DebateMessagesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        roomId: roomId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<ChatMessage>> createElement() {
    return _DebateMessagesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DebateMessagesProvider && other.roomId == roomId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, roomId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin DebateMessagesRef on AutoDisposeStreamProviderRef<List<ChatMessage>> {
  /// The parameter `roomId` of this provider.
  String get roomId;
}

class _DebateMessagesProviderElement
    extends AutoDisposeStreamProviderElement<List<ChatMessage>>
    with DebateMessagesRef {
  _DebateMessagesProviderElement(super.provider);

  @override
  String get roomId => (origin as DebateMessagesProvider).roomId;
}

String _$debateControllerHash() => r'193f5f462badf16a76d7d8fef557d94ab6793c7c';

/// See also [DebateController].
@ProviderFor(DebateController)
final debateControllerProvider =
    AutoDisposeNotifierProvider<DebateController, DebateState>.internal(
      DebateController.new,
      name: r'debateControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$debateControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$DebateController = AutoDisposeNotifier<DebateState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
