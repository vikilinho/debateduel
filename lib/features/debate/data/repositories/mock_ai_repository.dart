import '../../../../features/judging/data/models/debate_verdict.dart';
import '../models/chat_message.dart';
import '../models/debate_topic.dart';
import 'ai_repository.dart';

class MockAiRepository implements AIRepository {
  @override
  @override
  Future<List<DebateTopic>> getThreeTopics({
    String category = 'Random',
    String region = 'Global',
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Simple mock logic for specific categories
    if (category == 'Sports') {
      return [
        DebateTopic(
          id: 's1',
          title: 'Messi vs Ronaldo',
          description: 'Who is the GOAT?',
          category: 'Sports',
          difficulty: 1,
        ),
        DebateTopic(
          id: 's2',
          title: 'Video Replays',
          description: 'Do they ruin the flow?',
          category: 'Sports',
          difficulty: 3,
        ),
        DebateTopic(
          id: 's3',
          title: 'Esports are real sports',
          description: 'Digital athletes deserve recognition.',
          category: 'Sports',
          difficulty: 4,
        ),
      ];
    }

    return [
      DebateTopic(
        id: '1',
        title: 'Is a hotdog a sandwich?',
        description:
            'The age-old culinary debate about meat tube classification.',
        category: 'funny',
        difficulty: 1,
      ),
      DebateTopic(
        id: '2',
        title: 'Should we colonize Mars?',
        description:
            'Is becoming a multi-planetary species essential for survival?',
        category: 'tech',
        difficulty: 4,
      ),
      DebateTopic(
        id: '3',
        title: 'Does time exist?',
        description:
            'Is time a fundamental property of the universe or an illusion?',
        category: 'serious',
        difficulty: 5,
      ),
    ];
  }

  @override
  Future<String> generateDebateResponse(
    DebateTopic topic,
    String userMessage,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    return "I am the Mock AI. We are debating ${topic.title}. You said: $userMessage";
  }

  @override
  Future<String?> transcribeAudio(String path) async {
    await Future.delayed(const Duration(seconds: 2));
    return "This is a simulated transcription of the audio file.";
  }

  @override
  Future<DebateVerdict> judgeDebate(
    DebateTopic topic,
    List<ChatMessage> history,
  ) async {
    await Future.delayed(const Duration(seconds: 2));
    return DebateVerdict(
      winner: 'user',
      userScore: 88,
      aiScore: 75,
      reasoning:
          "The user consistently provided stronger logical fallacies... just kidding. Good points on ${topic.title}!",
    );
  }
}
