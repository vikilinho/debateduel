enum DebatePhase { intro, userTurn, aiProcessing, aiTurn, verdict }

class DebateState {
  final DebatePhase phase;
  final int round; // 1 to 3
  final int timeLeft; // Seconds
  final bool isTimerActive;

  const DebateState({
    this.phase = DebatePhase.intro,
    this.round = 1,
    this.timeLeft = 60,
    this.isTimerActive = false,
  });

  DebateState copyWith({
    DebatePhase? phase,
    int? round,
    int? timeLeft,
    bool? isTimerActive,
  }) {
    return DebateState(
      phase: phase ?? this.phase,
      round: round ?? this.round,
      timeLeft: timeLeft ?? this.timeLeft,
      isTimerActive: isTimerActive ?? this.isTimerActive,
    );
  }
}
