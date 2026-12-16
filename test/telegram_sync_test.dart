import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:d2048/game_storage.dart';
import 'package:d2048/main.dart';
import 'package:d2048/settings_keys.dart';
import 'package:d2048/settings_model.dart';
import 'package:d2048/telegram_service.dart';

Future<SharedPreferences> freshPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parseGamesStrict: page still has v2 lines but nothing parses -> throws instead of faking 0 new', () {
    // 版型改了：訊息節點對不到，但文字還在 → 報錯，不裝成「沒有新記錄」
    expect(
      () => TelegramService.parseGamesStrict('<div class="other">d2048 v2 abc 20261215 4 Amy 100</div>'),
      throwsA(isA<TelegramException>()),
    );
    // 真的空頻道（沒有 v2 文字）→ 空清單是正常結果
    expect(TelegramService.parseGamesStrict('<div>hello</div>'), isEmpty);
  });

  test('mergeHistory: appends only what is new; player-name whitespace is normalized for dedupe', () async {
    final prefs = await freshPrefs();
    final st = GameStorage(prefs);
    await st.appendHistory(const GameRecord(date: 20261201, size: 4, player: 'Amy L', score: 100));
    final added = await st.mergeHistory([
      const GameRecord(date: 20261201, size: 4, player: 'Amy L', score: 100), // 完全重複 → 跳過
      const GameRecord(date: 20261201, size: 4, player: 'Amy  L', score: 100), // 雙空格 → 正規化後同列 → 跳過
      const GameRecord(date: 20261202, size: 5, player: 'Bob', score: 250), // 新列
      const GameRecord(date: 20261202, size: 5, player: 'Bob', score: 250), // incoming 內部重複 → 跳過
    ]);
    expect(added, 1);
    expect(st.loadHistory(), hasLength(2));
    // 同一批再匯一次 → 冪等
    expect(await st.mergeHistory([const GameRecord(date: 20261202, size: 5, player: 'Bob', score: 250)]), 0);
    expect(st.loadHistory(), hasLength(2));
  });

  test('mergeHistory: respects the 1000-row cap, dropping the oldest (same as appendHistory)', () async {
    final prefs = await freshPrefs();
    final st = GameStorage(prefs);
    final pre = [
      for (var i = 0; i < 999; i++) GameRecord(date: 20260101 + i, size: 4, player: 'Amy', score: i),
    ];
    await prefs.setString(Prefs.gameHistory, jsonEncode([for (final r in pre) r.toJson()]));
    final added = await st.mergeHistory([
      for (var i = 0; i < 5; i++) GameRecord(date: 20270101 + i, size: 4, player: 'Bob', score: 1000 + i),
    ]);
    expect(added, 5);
    final h = st.loadHistory();
    expect(h, hasLength(PrefsDefaults.gameHistoryLimit));
    expect(h.first.score, 4); // 999＋5＝1004 → 最老 4 筆被丟
    expect(h.last.score, 1004);
  });

  testWidgets('settings telegram section: Sync button with blank channel is rejected, nothing written',
      (tester) async {
    final prefs = await freshPrefs();
    await GameStorage(prefs).addPlayer('Amy');
    final settings = await SettingsModel.load(prefs);
    await tester.pumpWidget(Game2048App(settings: settings, prefs: prefs, random: Random(42)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    // 同 telegram_settings_test 的手法：ensureVisible 再點。
    await tester.ensureVisible(find.text('Sync'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sync'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Invalid channel'), findsOneWidget);
    expect(GameStorage(prefs).loadHistory(), isEmpty); // 零寫入
  });
}
