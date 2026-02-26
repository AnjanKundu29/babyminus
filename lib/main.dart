import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BabyMinusApp());
}

const neonPink = Color(0xFFFE019A);
const bgDark = Color(0xFF071A2C);

class BabyMinusApp extends StatelessWidget {
  const BabyMinusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

////////////////////////////////////////////////////////////
/// HOME SCREEN
////////////////////////////////////////////////////////////

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int bestScore = 0;

  @override
  void initState() {
    super.initState();
    loadBest();
  }

  Future<void> loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    bestScore = prefs.getInt("best") ?? 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF061421), Color(0xFF0D2740)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: const [
                  Text(
                    "baby",
                    style: TextStyle(
                        fontSize: 42,
                        color: Colors.white,
                        fontWeight: FontWeight.w300),
                  ),
                  Text(
                    "Minus",
                    style: TextStyle(
                        fontSize: 52,
                        color: neonPink,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "FAST MATH. NO MISTAKES.",
                    style: TextStyle(color: Colors.white38),
                  )
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const GameScreen()),
                  );
                },
                child: Container(
                  width: size.width * 0.35,
                  height: size.width * 0.35,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF0F7B), Color(0xFFFE019A)],
                    ),
                  ),
                  child: const Icon(Icons.play_arrow,
                      size: 60, color: Colors.white),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  "BEST SCORE  $bestScore",
                  style: const TextStyle(color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// GAME SCREEN
////////////////////////////////////////////////////////////

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int num1 = 0;
  int num2 = 0;
  int correct = 0;
  List<int> options = [];

  int score = 0;
  double timeProgress = 1;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    generateQuestion();
    startTimer();
  }

  void generateQuestion() {
    final random = Random();

    num1 = random.nextInt(90) + 10;
    num2 = random.nextInt(num1);

    correct = num1 - num2;

    int wrong;
    do {
      wrong = correct + random.nextInt(10) - 5;
    } while (wrong == correct || wrong < 0);

    options = [correct, wrong]..shuffle();

    setState(() {});
  }

  void startTimer() {
    timer?.cancel();
    timeProgress = 1;

    timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      timeProgress -= 0.02;

      if (timeProgress <= 0) {
        endGame();
      }

      setState(() {});
    });
  }

  void selectAnswer(int value) {
    if (value == correct) {
      score++;
      generateQuestion();
      startTimer();
    } else {
      endGame();
    }
  }

  void endGame() async {
    timer?.cancel();

    final prefs = await SharedPreferences.getInstance();
    int best = prefs.getInt("best") ?? 0;

    if (score > best) {
      await prefs.setInt("best", score);
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) => GameOverScreen(score: score)),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF061421), Color(0xFF0D2740)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              LinearProgressIndicator(
                value: timeProgress,
                backgroundColor: Colors.white12,
                color: neonPink,
                minHeight: 8,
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
                      "$num1",
                      style: const TextStyle(
                          fontSize: 60,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    const Text("-",
                        style:
                            TextStyle(fontSize: 40, color: neonPink)),
                    Text(
                      "$num2",
                      style: const TextStyle(
                          fontSize: 60,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    const Text("?",
                        style: TextStyle(
                            fontSize: 40,
                            color: Colors.white38)),
                  ],
                ),
              ),
              Column(
                children: options
                    .map(
                      (value) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: 20),
                        child: answerButton(value),
                      ),
                    )
                    .toList(),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget answerButton(int value) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: () => selectAnswer(value),
        child: Text(
          "$value",
          style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// GAME OVER
////////////////////////////////////////////////////////////

class GameOverScreen extends StatelessWidget {
  final int score;

  const GameOverScreen({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF061421), Color(0xFF0D2740)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "GAME OVER",
                    style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: neonPink),
                  ),
                  const SizedBox(height: 40),
                  const Text("YOUR SCORE",
                      style: TextStyle(color: Colors.white38)),
                  const SizedBox(height: 10),
                  Text(
                    "$score",
                    style: const TextStyle(
                        fontSize: 80,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: neonPink,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 60, vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const GameScreen()),
                      );
                    },
                    child: const Text("PLAY AGAIN"),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const HomeScreen()),
                      );
                    },
                    child: const Text("HOME",
                        style:
                            TextStyle(color: Colors.white)),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}