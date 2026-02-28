import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/constants.dart';
import '../providers/game_provider.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final size = MediaQuery.of(context).size;

    if (game.isGameOver && game.finalScore != null) {
      final score = game.finalScore!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<GameProvider>().clearGameOverState();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameOverScreen(score: score),
          ),
        );
      });
    }

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bgGradientStart, bgGradientEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  LinearProgressIndicator(
                    value: game.timeProgress.clamp(0.0, 1.0),
                    backgroundColor: Colors.white12,
                    color: neonPink,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 16),
                  if (game.streak > 0)
                    Text(
                      'Streak: ${game.streak}',
                      style: const TextStyle(
                        color: neonPink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              Container(
                width: size.width * 0.85,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  children: [
                    Text(
                      '${game.num1}',
                      style: const TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _displaySymbol(game.operationSymbol),
                      style: const TextStyle(
                        fontSize: 40,
                        color: neonPink,
                      ),
                    ),
                    Text(
                      '${game.num2}',
                      style: const TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '?',
                      style: TextStyle(
                        fontSize: 40,
                        color: Colors.white38,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: game.options
                    .map(
                      (value) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _answerButton(context, value, game),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _displaySymbol(String op) {
    switch (op) {
      case '*':
        return '×';
      case '/':
        return '÷';
      default:
        return op;
    }
  }

  Widget _answerButton(BuildContext context, int value, GameProvider game) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white10,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: () => game.selectAnswer(value),
        child: Text(
          '$value',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
