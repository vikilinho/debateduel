import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/debate_provider.dart';
import '../providers/topic_provider.dart'; // To access aiRepository
import '../../data/models/chat_message.dart';
import '../providers/debate_state.dart';
import '../widgets/circular_timer_widget.dart';

class DebateArenaScreen extends ConsumerStatefulWidget {
  final String topicId; // This is receiving the roomId now

  const DebateArenaScreen({super.key, required this.topicId});

  static const Color _deepTeal = Color(0xFF006D5B);
  static const Color _lightTealTint = Color(
    0xFFE0F2F1,
  ); // Light teal for opponent background
  static const Color _pureBlack = Color(0xFF000000);
  static const Color _pureWhite = Color(0xFFFFFFFF);

  @override
  ConsumerState<DebateArenaScreen> createState() => _DebateArenaScreenState();
}

class _DebateArenaScreenState extends ConsumerState<DebateArenaScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Start the debate timer explicitly when entering the screen
    Future.microtask(() {
      ref.read(debateControllerProvider.notifier).startDebate();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleDebateEnd() async {
    // Show a loading indicator or snackbar?
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Debate Concluded! Generating Verdict...')),
    );

    // Call endDebate to get the verdict
    final verdict = await ref
        .read(debateControllerProvider.notifier)
        .endDebate(widget.topicId);

    if (mounted && verdict != null) {
      context.push('/verdict', extra: verdict);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomId = widget.topicId;

    // Watch the stream of messages for this room
    final messagesAsync = ref.watch(debateMessagesProvider(roomId));

    // Watch the controller state
    final debateState = ref.watch(debateControllerProvider);
    final isThinking = debateState.phase == DebatePhase.aiProcessing;

    // Listen for state changes (Timer and Phase)
    ref.listen(debateControllerProvider, (previous, next) {
      // 1. Auto-Submit on Timer Expiry
      if (previous?.timeLeft != 0 &&
          next.timeLeft == 0 &&
          next.phase == DebatePhase.userTurn) {
        // If text is empty, provide a default
        if (_textController.text.trim().isEmpty) {
          _textController.text = "I rest my case.";
        }

        // Send the message
        ref
            .read(debateControllerProvider.notifier)
            .sendMessage(roomId, _textController.text);
        _textController.clear();
      }

      // 2. Auto-Navigate on Verdict Phase
      if (previous?.phase != DebatePhase.verdict &&
          next.phase == DebatePhase.verdict) {
        _handleDebateEnd();
      }
    });

    return Scaffold(
      backgroundColor: DebateArenaScreen._pureWhite,
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              'Debate Arena',
              style: TextStyle(
                color: DebateArenaScreen._deepTeal,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Round ${debateState.round} / 3',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: DebateArenaScreen._pureWhite,
        iconTheme: const IconThemeData(color: DebateArenaScreen._deepTeal),
        elevation: 1,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: DebateArenaScreen._deepTeal, height: 1.0),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircularTimerWidget(
              timeLeft: debateState.timeLeft,
              totalTime: 60,
            ),
          ),
          Consumer(
            builder: (context, ref, child) {
              return TextButton(
                onPressed: isThinking
                    ? null
                    : () {
                        _handleDebateEnd();
                      },
                child: isThinking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: DebateArenaScreen._deepTeal,
                        ),
                      )
                    : const Text(
                        'End',
                        style: TextStyle(
                          color: DebateArenaScreen._deepTeal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Message List
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                final displayList = [...messages];
                // Add ephemeral thinking bubble if AI is thinking
                if (isThinking) {
                  displayList.add(
                    ChatMessage(
                      id: 'thinking',
                      content: '...',
                      isUser: false,
                      timestamp: DateTime.now(),
                      isThinking: true,
                    ),
                  );
                }

                if (displayList.isEmpty) {
                  return const Center(child: Text("Start the debate!"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  itemCount: displayList.length,
                  itemBuilder: (context, index) {
                    final message = displayList[index];
                    return _ChatBubble(
                      message: message,
                      isUser: message.isUser,
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: DebateArenaScreen._deepTeal,
                ),
              ),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),

          // Bottom Control Bar
          _BottomControlBar(
            roomId: roomId,
            controller: _textController, // Pass the controller
            enabled: debateState.phase == DebatePhase.userTurn,
            onSend: (text) {
              ref
                  .read(debateControllerProvider.notifier)
                  .sendMessage(roomId, text);
              _textController.clear(); // Clear it here if triggered from UI
            },
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isUser;

  const _ChatBubble({required this.message, required this.isUser});

  @override
  Widget build(BuildContext context) {
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = isUser
        ? DebateArenaScreen._pureWhite
        : DebateArenaScreen._lightTealTint;
    final textColor = isUser
        ? DebateArenaScreen._pureBlack
        : DebateArenaScreen._deepTeal;
    final borderColor = isUser ? Colors.grey.shade300 : Colors.transparent;

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.8,
          ),
          decoration: BoxDecoration(
            color: bubbleColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
              bottomRight: isUser ? Radius.zero : const Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: message.isThinking
              ? SizedBox(
                  width: 40,
                  height: 20,
                  child: Center(child: _TypingIndicator(color: textColor)),
                )
              : Text(
                  message.content,
                  style: TextStyle(color: textColor, fontSize: 16, height: 1.4),
                ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            isUser ? "You" : "Opponent",
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  final Color color;
  const _TypingIndicator({required this.color});
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return FadeTransition(
          opacity: Tween(begin: 0.2, end: 1.0).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(
                index * 0.2,
                0.6 + index * 0.2,
                curve: Curves.easeInOut,
              ),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}

class _BottomControlBar extends ConsumerStatefulWidget {
  final Function(String) onSend;
  final String roomId;
  final bool enabled;
  final TextEditingController controller;

  const _BottomControlBar({
    required this.onSend,
    required this.roomId,
    required this.controller,
    this.enabled = true,
  });

  @override
  ConsumerState<_BottomControlBar> createState() => _BottomControlBarState();
}

class _BottomControlBarState extends ConsumerState<_BottomControlBar> {
  final _audioRecorder = AudioRecorder(); // Keep recorder internal

  // No internal controller anymore

  bool _isAudioMode = false;
  bool _isRecording = false;

  @override
  void dispose() {
    _audioRecorder.dispose();
    super.dispose();
  }

  void _handleSend() {
    if (widget.controller.text.trim().isNotEmpty) {
      widget.onSend(widget.controller.text);
      // Parent's onSend logic clears it, or we clear it here?
      // Passed wrapper doesn't clear.
      // Let's clear it here if needed, but the parent also clears it on auto-send.
      // It's safer if this widget just calls onSend.
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(const RecordConfig(), path: path);

        setState(() {
          _isRecording = true;
        });
      } else {
        debugPrint('Permission denied');
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });

      if (path != null) {
        debugPrint('Recorded to $path');

        // Transcribe via AI Repository
        try {
          final aiRepo = ref.read(aiRepositoryProvider);
          // Show some UI feedback?
          // For now, assume repository returns text
          final text = await aiRepo.transcribeAudio(path);
          if (text != null && text.isNotEmpty) {
            // Update controller text instead of sending immediately?
            // Or just send.
            // Let's just update text so user can review?
            // User requested "Audio Mode" usually implies dictated typing.
            // But for now, let's just send for simplicity as per previous code.
            widget.onSend(text);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Audio Transcription Failed')),
            );
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error Transcribing Audio')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: DebateArenaScreen._pureWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Toggle Mode
          IconButton(
            icon: Icon(
              _isAudioMode ? Icons.keyboard : Icons.mic,
              color: DebateArenaScreen._pureBlack,
            ),
            onPressed: !widget.enabled
                ? null
                : () {
                    setState(() {
                      _isAudioMode = !_isAudioMode;
                    });
                  },
          ),
          const SizedBox(width: 8),

          // Input Area
          Expanded(
            child: _isAudioMode
                ? GestureDetector(
                    onLongPressStart: widget.enabled
                        ? (_) => _startRecording()
                        : null,
                    onLongPressEnd: widget.enabled
                        ? (_) => _stopRecording()
                        : null,
                    child: _WaveformVisualizer(
                      isActive: _isRecording,
                      enabled: widget.enabled,
                    ),
                  )
                : TextField(
                    controller: widget.controller,
                    enabled: widget.enabled,
                    decoration: InputDecoration(
                      hintText: widget.enabled
                          ? 'Type your argument...'
                          : 'Wait for your turn...',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: DebateArenaScreen._pureWhite,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: DebateArenaScreen._deepTeal,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: DebateArenaScreen._deepTeal,
                          width: 2.0,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
          ),
          const SizedBox(width: 8),

          // Send Button
          if (!_isAudioMode)
            FloatingActionButton(
              mini: true,
              onPressed: widget.enabled ? _handleSend : null,
              backgroundColor: widget.enabled
                  ? DebateArenaScreen._pureBlack
                  : Colors.grey,
              elevation: 0,
              child: const Icon(
                Icons.arrow_upward,
                color: Colors.white,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}

class _WaveformVisualizer extends StatefulWidget {
  final bool isActive;
  final bool enabled;
  const _WaveformVisualizer({required this.isActive, this.enabled = true});

  @override
  State<_WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<_WaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: widget.isActive
            ? DebateArenaScreen._deepTeal.withOpacity(0.1)
            : DebateArenaScreen._lightTealTint,
        borderRadius: BorderRadius.circular(24),
        border: widget.isActive
            ? Border.all(color: DebateArenaScreen._deepTeal, width: 2)
            : null,
      ),
      child: Center(
        child: widget.isActive
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(10, (index) {
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final h =
                          10 +
                          20 *
                              (0.5 +
                                  0.5 *
                                      (index % 2 == 0 ? 1 : -1) *
                                      (_controller.value).abs());
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: 4,
                        height: h,
                        decoration: BoxDecoration(
                          color: DebateArenaScreen._deepTeal,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    },
                  );
                }),
              )
            : Text(
                widget.enabled ? "Hold to Record" : "Wait for your turn...",
                style: TextStyle(
                  color: widget.enabled
                      ? DebateArenaScreen._deepTeal
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
