import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../game_storage.dart';
import '../settings_keys.dart';

/// 排行榜列：rank（粗體前 3 名）、name、日期、score。
Widget _rankRow({
  required String rank,
  required String name,
  required String date,
  required String score,
  required bool bold,
}) =>
    ListTile(
      dense: true,
      leading: Text(rank, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      title: Text(name),
      subtitle: Text(date),
      trailing: Text(score),
    );

String _formatDate(int yyyymmdd) {
  final y = yyyymmdd ~/ 10000;
  final m = (yyyymmdd ~/ 100) % 100;
  final d = yyyymmdd % 100;
  return '$y-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
}

/// 期間濾鏡：今天／本週（週一）／本月／今年的起點；null = 全部。
enum _Period { today, week, month, year, all }

DateTime? _periodStart(_Period p) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  switch (p) {
    case _Period.today:
      return today;
    case _Period.week:
      return today.subtract(Duration(days: now.weekday - 1));
    case _Period.month:
      return DateTime(now.year, now.month, 1);
    case _Period.year:
      return DateTime(now.year, 1, 1);
    case _Period.all:
      return null;
  }
}

const _segLabel = TextStyle(fontSize: 13);

/// 本地排行榜：一局一列（跨玩家），期間×格數篩選，分數高→低，取前 N。
class LeaderboardDialog extends StatefulWidget {
  final List<GameRecord> records;
  final int initialSize;

  const LeaderboardDialog({super.key, required this.records, required this.initialSize});

  @override
  State<LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<LeaderboardDialog> {
  var _period = _Period.all; // 預設「全部」：家庭不會天天玩，「今天」通常是空的
  late var _size = widget.initialSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final start = _periodStart(_period);
    final entries = widget.records
        .where((r) => r.size == _size)
        .where((r) =>
            start == null ||
            !DateTime(r.date ~/ 10000, r.date ~/ 100 % 100, r.date % 100).isBefore(start))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    final shown = entries.length > PrefsDefaults.leaderboardTopN
        ? PrefsDefaults.leaderboardTopN
        : entries.length;
    return AlertDialog(
      title: Text(l.leaderboard),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 兩列選擇器都包 FittedBox：窄螢幕或系統字體放大時不溢出（同 Undo/New Game 那排的做法）。
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SegmentedButton<_Period>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: _Period.today, label: Text(l.periodToday, style: _segLabel)),
                  ButtonSegment(value: _Period.week, label: Text(l.periodWeek, style: _segLabel)),
                  ButtonSegment(value: _Period.month, label: Text(l.periodMonth, style: _segLabel)),
                  ButtonSegment(value: _Period.year, label: Text(l.periodYear, style: _segLabel)),
                  ButtonSegment(value: _Period.all, label: Text(l.periodAll, style: _segLabel)),
                ],
                selected: {_period},
                onSelectionChanged: (v) => setState(() => _period = v.first),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final s in PrefsDefaults.boardSizeOptions)
                    ButtonSegment<int>(value: s, label: Text('$s×$s', style: _segLabel)),
                ],
                selected: {_size},
                onSelectionChanged: (v) => setState(() => _size = v.first),
              ),
            ),
            const Divider(),
            entries.isEmpty
                ? Text(l.noScores)
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: shown,
                    itemBuilder: (context, i) {
                      final r = entries[i];
                      return _rankRow(
                        rank: '${i + 1}',
                        name: r.player,
                        date: _formatDate(r.date),
                        score: '${r.score}',
                        bold: i < 3,
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
