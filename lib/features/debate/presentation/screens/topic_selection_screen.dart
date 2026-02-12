import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/topic_provider.dart';
import '../../data/models/debate_topic.dart';
import '../providers/debate_provider.dart';

class TopicSelectionScreen extends ConsumerWidget {
  const TopicSelectionScreen({super.key});

  static const Color _deepTeal = Color(0xFF006D5B);
  static const Color _pureBlack = Color(0xFF000000);
  static const Color _deepCharcoal = Color(0xFF1E1E1E); // Improved readability
  static const Color _pureWhite = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicsAsync = ref.watch(debateTopicsProvider);

    return Scaffold(
      backgroundColor: _pureWhite,
      appBar: AppBar(
        backgroundColor: _pureWhite,
        centerTitle: true,
        title: const Text(
          'Choose Your Battle',
          style: TextStyle(color: _deepTeal, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: _deepTeal, height: 1.0),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.public, color: _deepTeal),
            tooltip: 'Select Region',
            onPressed: () => _showRegionSelector(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: _deepTeal),
            onPressed: () {
              ref.read(debateTopicsProvider.notifier).refreshTopics();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const _CategorySelector(),
          Expanded(
            child: topicsAsync.when(
              data: (topics) => _TopicList(topics: topics),
              loading: () => const Center(
                child: CircularProgressIndicator(color: _deepTeal),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        error.toString().replaceAll('Exception: ', ''),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(debateTopicsProvider.notifier).refreshTopics();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pureBlack,
                        foregroundColor: _pureWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRegionSelector(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return const _RegionSelectorModal();
      },
    );
  }
}

class _CategorySelector extends ConsumerWidget {
  const _CategorySelector();

  static const _categories = [
    'Random',
    'Sports',
    'History',
    'Politics',
    'Pop Culture',
    'Science',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                ref
                    .read(selectedCategoryProvider.notifier)
                    .setCategory(category);
                // Trigger refresh immediately is handled by the provider watch
              }
            },
            selectedColor: TopicSelectionScreen._deepTeal,
            backgroundColor: TopicSelectionScreen._pureWhite,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : TopicSelectionScreen._deepTeal,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected
                    ? Colors.transparent
                    : TopicSelectionScreen._deepTeal.withOpacity(0.5),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RegionSelectorModal extends ConsumerWidget {
  const _RegionSelectorModal();

  static const _regions = [
    'Global',
    'Africa',
    'Europe',
    'Asia',
    'North America',
    'South America',
    'Oceania',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRegion = ref.watch(selectedRegionProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Region",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: TopicSelectionScreen._deepTeal,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _regions.map((region) {
              final isSelected = region == currentRegion;
              return ChoiceChip(
                label: Text(region),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    ref.read(selectedRegionProvider.notifier).setRegion(region);
                    Navigator.pop(context); // Close modal
                    // ref.read(debateTopicsProvider.notifier).refreshTopics(); // Auto-refresh logic in provider handles this?
                    // actually, unlike category, we might want to trigger explicit refresh if the provider doesn't auto-watch?
                    // Wait, DebateTopics watches both. So setting it will trigger a rebuild.
                  }
                },
                selectedColor: TopicSelectionScreen._deepTeal,
                backgroundColor: TopicSelectionScreen._pureWhite,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : TopicSelectionScreen._deepTeal,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected
                        ? Colors.transparent
                        : TopicSelectionScreen._deepTeal.withOpacity(0.5),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TopicList extends StatelessWidget {
  final List<DebateTopic> topics;

  const _TopicList({required this.topics});

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) {
      return const Center(
        child: Text(
          "No topics found. Be the first to add one!",
          style: TextStyle(color: TopicSelectionScreen._deepCharcoal),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: topics.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final topic = topics[index];
        return _TopicCard(topic: topic);
      },
    );
  }
}

class _TopicCard extends ConsumerWidget {
  final DebateTopic topic;

  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 2,
      color: TopicSelectionScreen._pureWhite,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          // Show loading or just wait? Better UI would be loading state.
          // For now, async await is fine.
          try {
            final roomId = await ref
                .read(firestoreDebateRepositoryProvider)
                .createDebateRoom(topic);
            if (context.mounted) {
              context.push('/debate/$roomId');
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error creating room: $e')),
              );
            }
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: const Border(
              left: BorderSide(
                color: TopicSelectionScreen._deepTeal,
                width: 4.0,
              ),
            ),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getCategoryIcon(topic.category),
                    color: TopicSelectionScreen._deepTeal,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    topic.category.toUpperCase(),
                    style: const TextStyle(
                      color: TopicSelectionScreen._deepTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Spacer(),
                  _DifficultyBadge(difficulty: topic.difficulty),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                topic.title,
                style: const TextStyle(
                  color: TopicSelectionScreen._deepCharcoal,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                topic.description,
                style: TextStyle(
                  color: TopicSelectionScreen._deepCharcoal.withOpacity(0.8),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: TopicSelectionScreen._pureBlack,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "Start Debate",
                    style: TextStyle(
                      color: TopicSelectionScreen._pureWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'funny':
        return Icons.emoji_emotions_outlined;
      case 'serious':
        return Icons.gavel_outlined;
      case 'tech':
        return Icons.computer_outlined;
      default:
        return Icons.topic_outlined;
    }
  }
}

class _DifficultyBadge extends StatelessWidget {
  final int difficulty;

  const _DifficultyBadge({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          Icons.circle,
          size: 8,
          color: index < difficulty
              ? TopicSelectionScreen._deepTeal
              : Colors.grey.withOpacity(0.3),
        );
      }),
    );
  }
}
