import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'features/debate/presentation/screens/topic_selection_screen.dart';
import 'features/debate/presentation/screens/debate_arena_screen.dart';
import 'features/judging/presentation/screens/verdict_screen.dart';
import 'features/judging/data/models/debate_verdict.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const TopicSelectionScreen(),
    ),
    GoRoute(
      path: '/debate/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DebateArenaScreen(topicId: id);
      },
    ),
    GoRoute(
      path: '/verdict',
      builder: (context, state) {
        final verdict = state.extra as DebateVerdict?;
        if (verdict != null) {
          return VerdictScreen(
            winnerName: verdict.winner == 'user' ? 'YOU' : 'AI',
            userScore: verdict.userScore,
            aiScore: verdict.aiScore,
            verdictSummary: verdict.reasoning,
          );
        }
        // Fallback Mock data
        return const VerdictScreen(
          winnerName: 'You',
          userScore: 85,
          aiScore: 72,
          verdictSummary:
              'Your arguments about the socioeconomic impact were compelling and well-structured, outpacing the AI\'s focus on theoretical ethics.',
        );
      },
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DebateDuel',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
