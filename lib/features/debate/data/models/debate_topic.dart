import 'dart:convert';

class DebateTopic {
  final String id;
  final String title;
  final String description;
  final String category; // 'funny', 'serious', or 'tech'
  final int difficulty;

  DebateTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
    };
  }

  factory DebateTopic.fromMap(Map<String, dynamic> map) {
    return DebateTopic(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      difficulty: map['difficulty']?.toInt() ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory DebateTopic.fromJson(String source) =>
      DebateTopic.fromMap(json.decode(source));
}
