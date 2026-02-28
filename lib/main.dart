import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/score_record.dart';
import 'utils/constants.dart';
import 'providers/settings_provider.dart';
import 'providers/score_history_provider.dart';
import 'providers/game_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ScoreRecordAdapter());
  await Hive.openBox<dynamic>(settingsBoxName);
  await Hive.openBox<ScoreRecord>(scoreHistoryBoxName);

  runApp(const BabyMinusApp());
}

class BabyMinusApp extends StatelessWidget {
  const BabyMinusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ScoreHistoryProvider()),
        ChangeNotifierProvider<GameProvider>(
          create: (context) => GameProvider(
            settingsProvider: context.read<SettingsProvider>(),
            scoreHistoryProvider: context.read<ScoreHistoryProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BabyMinus',
        theme: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: neonPink,
            surface: bgGradientEnd,
            onSurface: Colors.white,
          ),
          scaffoldBackgroundColor: bgGradientStart,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
