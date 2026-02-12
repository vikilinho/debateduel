import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/models/debate_topic.dart';
import '../../data/repositories/ai_repository.dart';

part 'topic_provider.g.dart';

@riverpod
AIRepository aiRepository(AiRepositoryRef ref) {
  return AIRepository();
}

@riverpod
class SelectedCategory extends _$SelectedCategory {
  @override
  String build() => 'Random';

  void setCategory(String category) {
    state = category;
  }
}

@riverpod
class SelectedRegion extends _$SelectedRegion {
  @override
  String build() => 'Global';

  void setRegion(String region) {
    state = region;
  }
}

@riverpod
class DebateTopics extends _$DebateTopics {
  @override
  FutureOr<List<DebateTopic>> build() async {
    // Watch category and region to auto-refresh
    final category = ref.watch(selectedCategoryProvider);
    final region = ref.watch(selectedRegionProvider);
    return _fetchTopics(category, region);
  }

  Future<List<DebateTopic>> _fetchTopics(String category, String region) async {
    final repository = ref.read(aiRepositoryProvider);
    try {
      return await repository.getThreeTopics(
        category: category,
        region: region,
      );
    } catch (e) {
      // Simple retry logic or rethrow
      rethrow;
    }
  }

  Future<void> refreshTopics() async {
    final category = ref.read(selectedCategoryProvider);
    final region = ref.read(selectedRegionProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTopics(category, region));
  }

  // Retry method exposed to UI if needed
  Future<void> retry() async {
    // Invalidate self to trigger rebuild
    ref.invalidateSelf();
    await future;
  }
}
