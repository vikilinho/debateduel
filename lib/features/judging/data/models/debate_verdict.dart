class DebateVerdict {
  final String winner; // 'user' or 'ai'
  final int userScore;
  final int aiScore;
  final String reasoning;

  DebateVerdict({
    required this.winner,
    required this.userScore,
    required this.aiScore,
    required this.reasoning,
  });

  factory DebateVerdict.fromJson(Map<String, dynamic> json) {
    return DebateVerdict(
      winner: json['winner'] as String,
      userScore: json['userScore'] as int,
      aiScore: json['aiScore'] as int,
      reasoning: json['reasoning'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'winner': winner,
      'userScore': userScore,
      'aiScore': aiScore,
      'reasoning': reasoning,
    };
  }
}
