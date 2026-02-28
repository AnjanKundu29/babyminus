import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../utils/constants.dart';
import '../models/score_record.dart';
import '../providers/settings_provider.dart';
import '../providers/score_history_provider.dart';

class ScoreHistoryScreen extends StatefulWidget {
  const ScoreHistoryScreen({super.key});

  @override
  State<ScoreHistoryScreen> createState() => _ScoreHistoryScreenState();
}

class _ScoreHistoryScreenState extends State<ScoreHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ScoreHistoryProvider>().ensureOpen();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final history = context.watch<ScoreHistoryProvider>();
    final records = history.records;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bgGradientStart, bgGradientEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text(
                  'Score history',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Save score history',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    Switch(
                      value: settings.saveScoreHistory,
                      onChanged: (v) => settings.setSaveScoreHistory(v),
                      activeTrackColor: neonPink.withValues(alpha: 0.5),
                      activeThumbColor: neonPink,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: records.isEmpty
                    ? const Center(
                        child: Text(
                          'No games yet.\nPlay to see your history here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white38, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: records.length,
                        itemBuilder: (context, index) {
                          final r = records[index];
                          return _RecordTile(record: r);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final ScoreRecord record;

  const _RecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, y • HH:mm');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _modeLabel(record.operationMode),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateFormat.format(record.dateTime),
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ],
            ),
            Text(
              '${record.score}',
              style: const TextStyle(
                color: neonPink,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _modeLabel(String mode) {
    switch (mode) {
      case modeAddition:
        return 'Addition';
      case modeSubtraction:
        return 'Subtraction';
      case modeMultiplication:
        return 'Multiplication';
      case modeDivision:
        return 'Division';
      case modeMixed:
        return 'Mixed';
      default:
        return mode;
    }
  }
}
