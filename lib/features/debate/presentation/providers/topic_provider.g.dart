// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topic_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$aiRepositoryHash() => r'8377b2a6f3a50309d2a2419f7454bd432a6406bb';

/// See also [aiRepository].
@ProviderFor(aiRepository)
final aiRepositoryProvider = AutoDisposeProvider<AIRepository>.internal(
  aiRepository,
  name: r'aiRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$aiRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AiRepositoryRef = AutoDisposeProviderRef<AIRepository>;
String _$selectedCategoryHash() => r'86f6fdc12c279a4d483a8c2ade82e41837a95db3';

/// See also [SelectedCategory].
@ProviderFor(SelectedCategory)
final selectedCategoryProvider =
    AutoDisposeNotifierProvider<SelectedCategory, String>.internal(
      SelectedCategory.new,
      name: r'selectedCategoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedCategoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedCategory = AutoDisposeNotifier<String>;
String _$selectedRegionHash() => r'e7feedcb269e58557e5795320593855c7f652c2f';

/// See also [SelectedRegion].
@ProviderFor(SelectedRegion)
final selectedRegionProvider =
    AutoDisposeNotifierProvider<SelectedRegion, String>.internal(
      SelectedRegion.new,
      name: r'selectedRegionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedRegionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedRegion = AutoDisposeNotifier<String>;
String _$debateTopicsHash() => r'7115fd6481a5831b989aaba92db66d89fa128b6a';

/// See also [DebateTopics].
@ProviderFor(DebateTopics)
final debateTopicsProvider =
    AutoDisposeAsyncNotifierProvider<DebateTopics, List<DebateTopic>>.internal(
      DebateTopics.new,
      name: r'debateTopicsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$debateTopicsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$DebateTopics = AutoDisposeAsyncNotifier<List<DebateTopic>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
