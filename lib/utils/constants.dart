import 'package:flutter/material.dart';

const Color neonPink = Color(0xFFFE019A);
const Color bgDark = Color(0xFF071A2C);
const Color bgGradientStart = Color(0xFF061421);
const Color bgGradientEnd = Color(0xFF0D2740);
const Color playButtonStart = Color(0xFFFF0F7B);
const Color playButtonEnd = Color(0xFFFE019A);

const String appTagline = 'Fast Maths. No Mistakes.';

// Operation mode keys (for persistence and display)
const String modeAddition = 'addition';
const String modeSubtraction = 'subtraction';
const String modeMultiplication = 'multiplication';
const String modeDivision = 'division';
const String modeMixed = 'mixed';

// Hive box names
const String scoreHistoryBoxName = 'score_history';
const String settingsBoxName = 'settings';

// Settings keys
const String keySaveScoreHistory = 'save_score_history';
const String keyBestScores = 'best_scores'; // JSON map mode -> best score

// Timer: 5 seconds per question (0.02 * 250 = 5s with 100ms ticks)
const double timerDecrementPerTick = 0.02;
const int timerTickMs = 100;
