import 'dart:convert';
import 'dart:io';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import '../../../../features/judging/data/models/debate_verdict.dart';
import '../models/chat_message.dart'; // Needed for List<ChatMessage> in signature
import '../models/debate_topic.dart';

class AIRepository {
  final GenerativeModel _topicModel;
  final GenerativeModel _chatModel;

  AIRepository({GenerativeModel? topicModel, GenerativeModel? chatModel})
    : _topicModel =
          topicModel ??
          FirebaseVertexAI.instance.generativeModel(
            model: 'gemini-2.0-flash',
            generationConfig: GenerationConfig(
              responseMimeType: 'application/json',
            ),
          ),
      _chatModel =
          chatModel ??
          FirebaseVertexAI.instance.generativeModel(model: 'gemini-2.0-flash');

  Future<List<DebateTopic>> getThreeTopics({
    String category = 'Random',
    String region = 'Global',
  }) async {
    final categoryPrompt = category == 'Random'
        ? "Generate 3 unique debate topics: 1 'Funny', 1 'Philosophical', 1 'Tech'."
        : "Generate 3 unique debate topics related to '$category'.";

    final regionPrompt = region == 'Global'
        ? "Ensure the topics have a global appeal."
        : "Ensure the topics are specifically relevant to the '$region' region/context.";

    final prompt =
        '''
      You are the Anti Gravity Topic Generator. $categoryPrompt
      $regionPrompt
      
      Return a JSON list of objects matching the following schema:
      [
        {
          "id": "unique_string",
          "title": "Topic Title",
          "description": "Short description of the topic",
          "category": "$category ($region)",
          "difficulty": 1-5
        }
      ]
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await _topicModel.generateContent(content);

      final responseText = response.text;
      if (responseText == null || responseText.isEmpty) {
        throw Exception('Empty response from AI');
      }

      final List<dynamic> jsonList = json.decode(responseText);
      return jsonList.map((json) => DebateTopic.fromMap(json)).toList();
    } catch (e) {
      // In a real app, log to Crashlytics
      print('Error generating topics: $e');
      throw Exception('Failed to generate topics: $e');
    }
  }

  Future<String> generateDebateResponse(
    DebateTopic topic,
    String userMessage,
  ) async {
    try {
      final prompt =
          '''
You are a skilled debater. You are debating the topic: "${topic.title}".
Topic Description: ${topic.description}

Your goal is to politely but firmly disagree with the user and provide counter-arguments.
Keep your responses concise (under 3 sentences).

User Argument: "$userMessage"
''';

      final content = [Content.text(prompt)];
      final response = await _chatModel.generateContent(content);

      return response.text ?? "I am speechless!";
    } catch (e) {
      print('Error generating debate response: $e');
      return "I'm having trouble thinking right now. ($e)";
    }
  }

  Future<String?> transcribeAudio(String path) async {
    try {
      // Create a specific model instance for transcription if needed, or use the default
      // 'gemini-1.5-flash' is good for multimodal

      // Read file bytes
      final fileBytes = await File(path).readAsBytes();

      final prompt = Content.multi([
        TextPart('Transcribe the following audio exactly as spoken.'),
        InlineDataPart('audio/m4a', fileBytes),
      ]);

      final response = await _chatModel.generateContent([prompt]);
      return response.text;
    } catch (e) {
      print('Error transcribing audio: $e');
      return null;
    }
  }

  Future<DebateVerdict> judgeDebate(
    DebateTopic topic,
    List<ChatMessage> history,
  ) async {
    try {
      final historyText = history
          .map((m) => '${m.isUser ? "User" : "AI"}: ${m.content}')
          .join('\n');

      final prompt =
          '''
You are an impartial debate judge.
Topic: "${topic.title}"
Description: ${topic.description}

Here is the debate transcript:
$historyText

Analyze the arguments. Decide who won based on logic, persuasion, and adherence to the topic.
Provide scores (0-100) for both sides.
Provide a concise "reasoning" (under 3 sentences) explaining the verdict.

Return a JSON object matching this schema:
{
  "winner": "user" or "ai",
  "userScore": 85,
  "aiScore": 80,
  "reasoning": "The user provided more concrete examples..."
}
''';

      final content = [Content.text(prompt)];
      final response = await _topicModel.generateContent(
        content,
      ); // Use topicModel for JSON response config

      final responseText = response.text;
      if (responseText == null || responseText.isEmpty) {
        throw Exception("Empty response from Judge AI");
      }

      // Clean up markdown block if present
      final jsonString = responseText
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final jsonMap = json.decode(jsonString);

      return DebateVerdict.fromJson(jsonMap);
    } catch (e) {
      print('Error judging debate: $e');
      // Return a fallback verdict to avoid crashing/stuck UI
      return DebateVerdict(
        winner: 'user',
        userScore: 0,
        aiScore: 0,
        reasoning:
            "The judge was unable to reach a verdict due to a technical error ($e).",
      );
    }
  }
}
