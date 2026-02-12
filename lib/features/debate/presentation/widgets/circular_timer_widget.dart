import 'package:flutter/material.dart';

class CircularTimerWidget extends StatelessWidget {
  final int timeLeft;
  final int totalTime;
  final VoidCallback? onTimerEnd;

  const CircularTimerWidget({
    super.key,
    required this.timeLeft,
    this.totalTime = 60,
    this.onTimerEnd,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate progress (1.0 to 0.0)
    final double progress = timeLeft / totalTime;

    // Determine color based on time left
    Color timerColor;
    if (progress > 0.5) {
      timerColor = const Color(0xFF006D5B); // Deep Teal (Green-ish)
    } else if (progress > 0.2) {
      timerColor = Colors.orangeAccent;
    } else {
      timerColor = Colors.redAccent;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 5,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(timerColor),
          ),
        ),
        Text(
          '$timeLeft',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: timerColor,
          ),
        ),
      ],
    );
  }
}
