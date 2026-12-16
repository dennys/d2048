import 'dart:convert';
import 'dart:math';

import 'package:d2048/game_storage.dart';
import 'package:d2048/main.dart';
import 'package:d2048/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleSavedAt = 1767225600000; // 2026-01-01T00:00:00Z

/// 手寫備份檔——與 README「Backup & restore」的範例同一結構：
/// 匯入端驗證的是「文件寫的格式」，不是匯出端的輸出（兩邊各自獨立成立）。
const _sampleBackup = {
  'app': 'd2048',
  'schema': 1,
  'exportedAt': '2026-12-15T10:00:00.000',
  'players': ['Amy', 'Bob'],
  'perPlayer': {
    'Amy': {
      'stats': {'gamesPlayed': 3, 'wins': 1, 'maxTile': 512, 'totalMerges': 40},
      'bestScores': {'4': 1024},
      'snapshots': [
        {
          'name': 's1',
          'boardSize': 4,
          'tiles': [
            {'id': 1, 'value': 2, 'row': 0, 'col': 0},
          ],
          'score': 100,
          'savedAt': _sampleSavedAt,
        },
      ],
    },
    'Bob': {
      'stats': {'gamesPlayed': 5, 'wins': 0, 'maxTile': 256, 'totalMerges': 12},
      'bestScores': <String, Object?>{},
      'snapshots': <Object?>[],
    },
  },
  'gameHistory': [
    {'date': 20261201, 'size': 4, 'player': 'Amy', 'score': 100},
    {'date': 20261202, 'size': 5, 'player': 'Bob', 'score': 250},
  ],
};

Future<GameStorage> freshStorage() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return GameStorage(prefs);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('exportBackupJson carries players, per-player data and history', () async {
    final st = await freshStorage();
    await st.addPlayer('Amy'); // 同時成為目前玩家
    await st.saveStats(GameStats(gamesPlayed: 3, wins: 1, maxTile: 512, totalMerges: 40), 'Amy');
    await st.saveSnapshotsFor('Amy', [
      BoardSnapshot(
        name: 's1',
        boardSize: 4,
        tiles: [(id: 1, value: 2, row: 0, col: 0)],
        score: 100,
        savedAt: DateTime.fromMillisecondsSinceEpoch(_sampleSavedAt),
      ),
    ]);
    await st.setBestScore(4, 1024); // Amy 還是目前玩家時寫
    await st.appendHistory(const GameRecord(date: 20261201, size: 4, player: 'Amy', score: 100));
    await st.addPlayer('Bob');

    final json = jsonDecode(st.exportBackupJson()) as Map<String, dynamic>;
    expect(json['app'], 'd2048');
    expect(json['schema'], GameStorage.backupSchema);
    expect(json['players'], ['Amy', 'Bob']);
    final perPlayer = json['perPlayer'] as Map<String, dynamic>;
    final amy = perPlayer['Amy'] as Map<String, dynamic>;
    expect(amy['stats']['gamesPlayed'], 3);
    expect(amy['bestScores']['4'], 1024);
    expect(amy['snapshots'], hasLength(1));
    expect((perPlayer['Bob'] as Map<String, dynamic>)['snapshots'], isEmpty);
    expect(json['gameHistory'], hasLength(1));
  });

  test('import into a fresh device restores everything without hijacking currentPlayer', () async {
    final st = await freshStorage();
    final r = await st.importBackup(jsonEncode(_sampleBackup));
    expect(r.ok, isTrue);
    expect(r.writeError, isNull);
    expect(r.playersAdded, 2);
    expect(st.loadPlayers(), ['Amy', 'Bob']);
    expect(st.currentPlayer, isEmpty); // 匯入不切換玩家
    expect(st.loadSnapshotsFor('Amy').single.name, 's1');
    expect(st.loadStatsFor('Bob').gamesPlayed, 5);
    expect(st.bestScoreFor('Amy', 4), 1024);
    expect(st.loadHistory(), hasLength(2));
  });

  test('importing the same backup twice is idempotent', () async {
    final st = await freshStorage();
    final text = jsonEncode(_sampleBackup);
    await st.importBackup(text);
    final r2 = await st.importBackup(text);
    expect(r2.ok, isTrue);
    expect(r2.playersAdded, 0);
    expect(r2.playersMerged, 2);
    expect(r2.snapshotsAdded, 0);
    expect(r2.snapshotsSkipped, 1); // Amy 的 s1 重複
    expect(r2.historyAdded, 0);
    expect(r2.historySkipped, 2);
    expect(st.loadHistory(), hasLength(2));
    expect(st.loadSnapshotsFor('Amy'), hasLength(1));
  });

  test('invalid backups are rejected with zero writes', () async {
    final st = await freshStorage();
    for (final bad in [
      'not json',
      '[1,2,3]',
      '{"app":"other","schema":1}',
      '{"app":"d2048","schema":99}',
      '{"app":"d2048","schema":"1"}',
    ]) {
      final r = await st.importBackup(bad);
      expect(r.ok, isFalse, reason: bad);
      expect(r.error, isNotNull, reason: bad);
    }
    expect(st.loadPlayers(), isEmpty);
    expect(st.loadHistory(), isEmpty);
    expect(st.loadSnapshotsFor('Amy'), isEmpty);
  });

  test('merge keeps existing player data and appends only what is new', () async {
    final st = await freshStorage();
    await st.addPlayer('Amy');
    await st.saveStats(GameStats(gamesPlayed: 9, wins: 2, maxTile: 256, totalMerges: 100), 'Amy');
    await st.saveSnapshotsFor('Amy', [
      // (name, savedAt) 與檔內 s1 相同 → 去重（盤面內容不同也視為同一張）
      BoardSnapshot(
        name: 's1',
        boardSize: 4,
        tiles: [(id: 9, value: 4, row: 1, col: 1)],
        score: 999,
        savedAt: DateTime.fromMillisecondsSinceEpoch(_sampleSavedAt),
      ),
      BoardSnapshot(
        name: 'local-only',
        boardSize: 4,
        tiles: [],
        score: 0,
        savedAt: DateTime.fromMillisecondsSinceEpoch(_sampleSavedAt - 1000),
      ),
    ]);
    await st.appendHistory(const GameRecord(date: 20261201, size: 4, player: 'Amy', score: 100));
    final r = await st.importBackup(jsonEncode(_sampleBackup));
    expect(r.playersAdded, 1); // Bob
    expect(r.playersMerged, 1); // Amy
    expect(st.loadStatsFor('Amy').gamesPlayed, 9); // 跳過、不覆蓋
    expect(st.loadSnapshotsFor('Amy'), hasLength(2)); // local-only ＋ s1（檔內 s1 被去重）
    expect(r.snapshotsAdded, 0);
    expect(r.snapshotsSkipped, 1);
    expect(r.historyAdded, 1); // Bob 那列
    expect(r.historySkipped, 1); // Amy 那列重複
    expect(st.currentPlayer, 'Amy'); // 匯入不換人
  });

  testWidgets('settings backup section: garbage paste shows the error and changes nothing',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await GameStorage(prefs).addPlayer('Amy');
    final settings = await SettingsModel.load(prefs);
    await tester.pumpWidget(Game2048App(settings: settings, prefs: prefs, random: Random(42)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    // 備份區在 stats 下方：按鈕列可能在 viewport 外，直接捲到按鈕再點
    //（同 settings screen 測試的手法；只捲到標題不夠，按鈕在說明文字下面）。
    final importBtn = find.widgetWithText(TextButton, 'Import');
    await tester.scrollUntilVisible(importBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(importBtn); // scrollUntilVisible 只看边缘进框；center 可能还在折叠线下
    await tester.pumpAndSettle();
    await tester.tap(importBtn);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'garbage{{{');
    // 對話框標題也是 'Import' → 取最後一個 TextButton（確認鍵）。
    await tester.tap(find.widgetWithText(TextButton, 'Import').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Import failed'), findsOneWidget);
    final st = GameStorage(prefs);
    expect(st.loadPlayers(), ['Amy']); // 零寫入
    expect(st.loadHistory(), isEmpty);
  });
}
