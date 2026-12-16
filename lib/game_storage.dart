import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_keys.dart';

/// 遊戲模式：normal = 普通局；daily = 家庭每日局（同 seed 開局）。
enum GameMode { normal, daily }

/// 每日 seed：本地日期 → int（如 2026-11-10 → 20261110）。
int dailySeedFor(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// board 上的一個方塊（序列化形式）。
typedef TileData = ({int id, int value, int row, int col});

/// TileData list → JSON map list（SavedGame／BoardSnapshot 共用，避免各寫一份）。
List<Map<String, dynamic>> _tilesToJson(List<TileData> tiles) =>
    [for (final t in tiles) {'id': t.id, 'value': t.value, 'row': t.row, 'col': t.col}];

/// JSON list → TileData list（SavedGame／BoardSnapshot 共用）。
List<TileData> _tilesFromJson(List<dynamic> json) => [
      for (final t in json)
        (
          id: t['id'] as int,
          value: t['value'] as int,
          row: t['row'] as int,
          col: t['col'] as int,
        ),
    ];

/// 自動存檔：目前遊戲狀態（不含 history）。
class SavedGame {
  final int boardSize;
  final List<TileData> tiles;
  final int score;
  final int moves;
  final int undoCount;
  final bool keepPlaying; // 過關後使用者選擇繼續
  final int? seed; // daily 局的 seed（normal 為 null）

  const SavedGame({
    required this.boardSize,
    required this.tiles,
    required this.score,
    required this.moves,
    required this.undoCount,
    required this.keepPlaying,
    this.seed,
  });

  Map<String, dynamic> toJson() => {
        'boardSize': boardSize,
        'tiles': _tilesToJson(tiles),
        'score': score,
        'moves': moves,
        'undoCount': undoCount,
        'keepPlaying': keepPlaying,
        if (seed != null) 'seed': seed,
      };

  factory SavedGame.fromJson(Map<String, dynamic> json) => SavedGame(
        boardSize: json['boardSize'] as int,
        tiles: _tilesFromJson(json['tiles'] as List<dynamic>),
        score: json['score'] as int,
        // 可選欄位給預設值：舊版 build 寫的存檔缺欄位時不要整份丟掉（靜默資料流失）。
        moves: json['moves'] as int? ?? 0,
        undoCount: json['undoCount'] as int? ?? 0,
        keepPlaying: json['keepPlaying'] as bool? ?? false,
        seed: json['seed'] as int?,
      );
}

/// 命名快照：某個 board 狀態的 bookmark（不含 history）。
class BoardSnapshot {
  final String name;
  final int boardSize;
  final List<TileData> tiles;
  final int score;
  final DateTime savedAt;

  const BoardSnapshot({
    required this.name,
    required this.boardSize,
    required this.tiles,
    required this.score,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'boardSize': boardSize,
        'tiles': _tilesToJson(tiles),
        'score': score,
        'savedAt': savedAt.millisecondsSinceEpoch,
      };

  factory BoardSnapshot.fromJson(Map<String, dynamic> json) => BoardSnapshot(
        name: json['name'] as String? ?? '',
        boardSize: json['boardSize'] as int,
        tiles: _tilesFromJson(json['tiles'] as List<dynamic>),
        score: json['score'] as int? ?? 0,
        savedAt: DateTime.fromMillisecondsSinceEpoch(json['savedAt'] as int? ?? 0),
      );
}

/// 累計統計（per-player）。
class GameStats {
  int gamesPlayed;
  int wins;
  int maxTile;
  int totalMerges;

  GameStats({
    this.gamesPlayed = 0,
    this.wins = 0,
    this.maxTile = 0,
    this.totalMerges = 0,
  });

  Map<String, dynamic> toJson() => {
        'gamesPlayed': gamesPlayed,
        'wins': wins,
        'maxTile': maxTile,
        'totalMerges': totalMerges,
      };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
        gamesPlayed: json['gamesPlayed'] as int? ?? 0,
        wins: json['wins'] as int? ?? 0,
        maxTile: json['maxTile'] as int? ?? 0,
        totalMerges: json['totalMerges'] as int? ?? 0,
      );
}

/// 一局結束的記錄（本地排行榜的原料），date 是 yyyymmdd（結束時的本地日期）。
class GameRecord {
  final int date;
  final int size;
  final String player;
  final int score;

  const GameRecord({
    required this.date,
    required this.size,
    required this.player,
    required this.score,
  });

  Map<String, dynamic> toJson() => {'date': date, 'size': size, 'player': player, 'score': score};

  factory GameRecord.fromJson(Map<String, dynamic> json) => GameRecord(
        date: json['date'] as int,
        size: json['size'] as int,
        player: json['player'] as String,
        score: json['score'] as int,
      );
}

/// 遊戲資料持久化（自動存檔／快照／最高分／統計／玩家）。
/// 使用者設定（語言、主題…）在 SettingsModel；這裡只管遊戲資料。
///
/// 所有遊戲資料按玩家 namespace（`<base>/<player>`）；[currentPlayer] 是
/// 目前玩家，切換玩家後 load/save 自動跟到新 namespace。
class GameStorage {
  GameStorage(this._prefs) {
    _migrateIfNeeded();
    currentPlayer = _prefs.getString(Prefs.currentPlayer) ?? '';
    // players 非空、current_player 卻不見（被清掉／備份還原到一半）時，所有讀寫會落在
    // `<base>/`（尾巴一個 /）→ 那位玩家的舊資料永遠讀不到，而且沒有任何提示。
    final players = loadPlayers();
    if (currentPlayer.isEmpty && players.isNotEmpty) currentPlayer = players.first;
  }
  final SharedPreferences _prefs;
  String currentPlayer = '';

  /// [loadPlayers] 讀到損毀的 players JSON 時為 true。
  ///
  /// 「沒有玩家」與「清單壞掉」必須區分：把損毀當成沒玩家 → 出「誰在玩」→
  /// 下一次 addPlayer 把清單蓋成 ['新名字'] → 舊玩家的全部資料永遠不可達。
  bool playersCorrupted = false;

  /// 最近一次寫入失敗的原因（null = 正常）。只有 [\_write] 會寫它：清單損毀由
  /// [playersCorrupted] 負責、UI 分開提示，兩者不可混（H-3）。
  ///
  /// SharedPreferences 是先同步改記憶體快取、再非同步落盤，所以寫入失敗時遊戲照玩、
  /// 讀得到的還是新值；只有「一直失敗 + app 被殺」才會真的丢進度。也因此**不做重試
  /// 佇列**：`GameScreen._persist` 每一步都重寫整份狀態，下一次成功寫入自然補回來。
  /// UI 端（`GameScreen._notifySaveFailure`）拿這個欄位提示一次。
  String? lastError;

  /// 全案唯一的寫入入口：失敗只記錄 + log，不往上抛（一個小遊戲不該因存檔失敗而崩）。
  Future<void> _write(String key, String value) async {
    try {
      // setString 也可能不抛、直接回 false（平台回報失敗）→ 也算失敗，否則這種失敗還是靜默成功。
      if (!await _prefs.setString(key, value)) {
        lastError = 'SharedPreferences.setString($key) reported failure';
        debugPrint('d2048 write $key failed: platform reported false');
        return;
      }
      lastError = null;
    } catch (e) {
      lastError = '$e';
      debugPrint('d2048 write $key failed: $e');
    }
  }

  /// 舊版（無 per-player）全域資料搬進預設玩家，只跑一次。
  void _migrateIfNeeded() {
    if (_prefs.containsKey(Prefs.players)) return;
    final oldKeys = [Prefs.savedGame, Prefs.snapshots, Prefs.bestScores, Prefs.stats];
    final players = <String>[];
    if (oldKeys.any(_prefs.containsKey)) {
      players.add(PrefsDefaults.defaultPlayer);
      for (final k in oldKeys) {
        final raw = _prefs.getString(k);
        if (raw != null) {
          _write('$k/${PrefsDefaults.defaultPlayer}', raw);
          _prefs.remove(k);
        }
      }
    }
    _write(Prefs.players, jsonEncode(players));
    if (players.isNotEmpty) _write(Prefs.currentPlayer, players.first);
  }

  List<String> loadPlayers() {
    final raw = _prefs.getString(Prefs.players);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>).whereType<String>().toList();
    } catch (e) {
      // 損毀 ≠ 沒有：照樣回空清單（呼叫端靠 [playersCorrupted] 分辨），但原始字串一律留著不動。
      // 不寫 [lastError]：那欄只記「寫入」失敗（H-3）——寫在這裡會讓 UI 把「清單壞掉」
      // 講成「存不進去」，還把後來真正的寫入失敗提示壓掉。
      playersCorrupted = true;
      debugPrint('d2048 players undecodable: $e');
      return [];
    }
  }

  /// 新增玩家（已存在則只切換）並設為目前玩家。
  ///
  /// 名字是使用者自己敲的：統一 trim + 限長（AppBar 標題與排行榜才不會被撐爆），
  /// 並用大小寫不分的方式去重（'Amy' / 'amy' 不該變成兩位玩家）。
  /// 回傳實際落地的玩家名（去空白、限長、與既有玩家大小寫去重後的結果）。
  Future<String> addPlayer(String name) async {
    final capped = String.fromCharCodes(name.trim().runes.take(PrefsDefaults.playerNameLimit));
    if (capped.isEmpty) return currentPlayer; // 全空白 → 不建玩家，也不換人
    if (playersCorrupted) return currentPlayer;
    // 清單讀不到 → 去重失去比對依據，打 'amy' 不會合併進 'Amy'，會多出一個空資料的幽靈
    // 玩家还把目前玩家切過去（本案不能刪也不能改名，就再也回不去了）。壞掉期間不新增也不換人。
    final players = loadPlayers();
    var canonical = capped;
    for (final p in players) {
      if (p.toLowerCase() == capped.toLowerCase()) {
        canonical = p; // 保留原 spelling，不另開一位
        break;
      }
    }
    if (!players.contains(canonical)) {
      players.add(canonical);
      await _write(Prefs.players, jsonEncode(players));
    }
    await setCurrentPlayer(canonical);
    return canonical;
  }

  Future<void> setCurrentPlayer(String name) async {
    currentPlayer = name;
    await _write(Prefs.currentPlayer, name);
  }

  String _key(String base, [String? player]) => '$base/${player ?? currentPlayer}';

  SavedGame? loadSavedGame(GameMode mode) {
    final raw = _prefs.getString(_key(mode == GameMode.daily ? Prefs.savedGameDaily : Prefs.savedGame));
    if (raw == null) return null;
    try {
      return SavedGame.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('d2048 saveGame undecodable: $e'); // 損毀存檔 → 當沒有，開新遊戲
      return null;
    }
  }

  /// [player] 由呼叫端在「排程當下」就給定（同 [setBestScore] 同步算 key 的做法）：
  /// 等寫入真正執行時 `currentPlayer` 可能已經被 `addPlayer` 翻掉了，到時才解析會寫到錯人 namespace。
  Future<void> saveGame(SavedGame game, GameMode mode, String player) async {
    final key = _key(mode == GameMode.daily ? Prefs.savedGameDaily : Prefs.savedGame, player);
    await _write(key, jsonEncode(game.toJson()));
  }

  List<BoardSnapshot> loadSnapshots() => loadSnapshotsFor(currentPlayer);

  /// 指定 [player] 的快照（[loadSnapshots] 是 currentPlayer 的便利包）。
  List<BoardSnapshot> loadSnapshotsFor(String player) {
    final raw = _prefs.getString(_key(Prefs.snapshots, player));
    if (raw == null) return [];
    final List<dynamic> decoded;
    try {
      decoded = jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return [];
    }
    // 逐個 parse：一個損毀的快照不該連累其他。
    final result = <BoardSnapshot>[];
    for (final e in decoded) {
      if (e is! Map<String, dynamic>) continue;
      try {
        result.add(BoardSnapshot.fromJson(e));
      } catch (_) {
        // 跳過損毀 entry
      }
    }
    return result;
  }

  Future<void> saveSnapshots(List<BoardSnapshot> list) => saveSnapshotsFor(currentPlayer, list);

  Future<void> saveSnapshotsFor(String player, List<BoardSnapshot> list) async {
    await _write(_key(Prefs.snapshots, player), jsonEncode([for (final s in list) s.toJson()]));
  }

  int bestScore(int size) => bestScoreFor(currentPlayer, size);

  int bestScoreFor(String player, int size) {
    final raw = _prefs.getString(_key(Prefs.bestScores, player));
    if (raw == null) return 0;
    try {
      return (jsonDecode(raw) as Map<String, dynamic>)[size.toString()] as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> setBestScore(int size, int score) async {
    final key = _key(Prefs.bestScores);
    final map = <String, int>{};
    final raw = _prefs.getString(key);
    if (raw != null) {
      try {
        for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries) {
          map[e.key] = e.value as int;
        }
      } catch (_) {
        // 損毀 → 重頭算
      }
    }
    map[size.toString()] = score;
    await _write(key, jsonEncode(map));
  }

  GameStats loadStats() => loadStatsFor(currentPlayer);

  GameStats loadStatsFor(String player) {
    final raw = _prefs.getString(_key(Prefs.stats, player));
    if (raw == null) return GameStats();
    try {
      return GameStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return GameStats();
    }
  }

  /// [player] 同 [saveGame]：排程當下就定型，不要在寫入執行時才讀 `currentPlayer`。
  Future<void> saveStats(GameStats stats, String player) async {
    await _write(_key(Prefs.stats, player), jsonEncode(stats.toJson()));
  }

  /// 排行榜逐局歷史（**全域**清單，非 per-player）。損毀 entry 跳過、不連累其他（同 [loadSnapshots]）。
  List<GameRecord> loadHistory() {
    final raw = _prefs.getString(Prefs.gameHistory);
    if (raw == null) return [];
    final List<dynamic> decoded;
    try {
      decoded = jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return [];
    }
    final result = <GameRecord>[];
    for (final e in decoded) {
      if (e is! Map<String, dynamic>) continue;
      try {
        result.add(GameRecord.fromJson(e));
      } catch (_) {
        // 跳過損毀 entry
      }
    }
    return result;
  }

  /// 加一局記錄；超過上限丟最老的。record 的 player 由呼叫端在排程當下就給定（同 [saveGame]）。
  Future<void> appendHistory(GameRecord record) async {
    final list = loadHistory()..add(record);
    while (list.length > PrefsDefaults.gameHistoryLimit) {
      list.removeAt(0);
    }
    await _write(Prefs.gameHistory, jsonEncode([for (final r in list) r.toJson()]));
  }

  /// 跨機同步（頻道抓回來的記錄）合併進本地歷史。非破壞性——只附加、不覆蓋：
  /// 去重用 [_historyKey]（incoming 內部也去重），超標丟最老（同 [appendHistory]）。回傳實際新增筆數。
  Future<int> mergeHistory(List<GameRecord> incoming) async {
    final local = loadHistory();
    final seen = {for (final h in local) _historyKey(h)};
    final fresh = <GameRecord>[];
    for (final r in incoming) {
      if (seen.add(_historyKey(r))) fresh.add(r);
    }
    if (fresh.isEmpty) return 0;
    final merged = [...local, ...fresh];
    while (merged.length > PrefsDefaults.gameHistoryLimit) {
      merged.removeAt(0);
    }
    await _write(Prefs.gameHistory, jsonEncode([for (final h in merged) h.toJson()]));
    return fresh.length;
  }

  // --- 備份（設定頁「備份與還原」）-----------------------------------------
  // 一份 JSON 帶全部遊戲資料：進行中存檔、使用者設定、Telegram 憑證**不在內**
  //（匯出檔會被分享出去，絕不帶 secrets——TODO E「必守的三條」）。

  /// 備份格式版號：不相容變更才進位；匯入端拒絕比這新的版本。
  static const backupSchema = 1;

  /// 組出完整備份 JSON；格式文件在 README「Backup & restore」節。
  String exportBackupJson() {
    final players = loadPlayers();
    final perPlayer = <String, Object?>{};
    for (final p in players) {
      final best = <String, int>{};
      for (final s in PrefsDefaults.boardSizeOptions) {
        final v = bestScoreFor(p, s);
        if (v > 0) best[s.toString()] = v;
      }
      perPlayer[p] = {
        'stats': loadStatsFor(p).toJson(),
        'bestScores': best,
        'snapshots': [for (final s in loadSnapshotsFor(p)) s.toJson()],
      };
    }
    return jsonEncode({
      'app': 'd2048',
      'schema': backupSchema,
      'exportedAt': DateTime.now().toIso8601String(),
      'players': players,
      'perPlayer': perPlayer,
      'gameHistory': [for (final r in loadHistory()) r.toJson()],
    });
  }

  /// 去重鍵。玩家名做空白正規化：頻道端的記錄把名字壓成單行
  /// （telegram_service 的 gameMessage），本機若有多餘空格會撞不上——備份匯入與跨機同步共用這把鍵。
  static String _historyKey(GameRecord r) =>
      '${r.date}|${r.size}|${r.player.replaceAll(RegExp(r'\s+'), ' ').trim()}|${r.score}';

  /// 匯入備份 JSON——**非破壞性合併**（這案對吃資料的罪證前科：A 組）：
  /// 新玩家整套進；既有玩家的 stats／bestScores 跳過（計數器合併語意不明），
  /// 快照以 (name, savedAt) 去重後附加、歷史以整列去重後附加（超標丟最老，同 [appendHistory]）。
  /// 不碰：current_player、進行中存檔、任何設定。**不用 [addPlayer]**：它會順便切目前玩家，
  /// 匯入不能 hijack 畫面。[ok]=false 時零寫入；落盤失敗見 [BackupImportResult.writeError]。
  Future<BackupImportResult> importBackup(String text) async {
    final r = BackupImportResult();
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      r.error = 'not valid JSON';
      return r;
    }
    if (decoded is! Map<String, dynamic>) {
      r.error = 'backup must be a JSON object';
      return r;
    }
    if (decoded['app'] != 'd2048') {
      r.error = 'not a d2048 backup';
      return r;
    }
    final schema = decoded['schema'];
    if (schema is! int || schema > backupSchema) {
      r.error = 'unsupported schema: $schema (this app understands up to $backupSchema)';
      return r;
    }
    if (playersCorrupted) {
      // 同 addPlayer 的守衛：清單讀不到時去重失去比對依據，匯入只會多幽靈玩家。
      r.error = 'player list is corrupted; restore it before importing';
      return r;
    }

    // 玩家名正規化比照 addPlayer：trim、限長、大小寫不分去重。
    final localPlayers = loadPlayers();
    final toAdd = <String>[];
    final matched = <String>{};
    for (final e in decoded['players'] as List<dynamic>? ?? const <dynamic>[]) {
      if (e is! String) continue;
      final capped = String.fromCharCodes(e.trim().runes.take(PrefsDefaults.playerNameLimit));
      if (capped.isEmpty) continue;
      var canonical = capped;
      for (final p in [...localPlayers, ...toAdd]) {
        if (p.toLowerCase() == capped.toLowerCase()) {
          canonical = p;
          break;
        }
      }
      if (localPlayers.contains(canonical)) {
        matched.add(canonical);
      } else if (!toAdd.contains(canonical)) {
        toAdd.add(canonical);
      }
    }
    r.playersAdded = toAdd.length;
    r.playersMerged = matched.length;

    final perPlayer = decoded['perPlayer'] is Map<String, dynamic>
        ? decoded['perPlayer'] as Map<String, dynamic>
        : const <String, dynamic>{};
    for (final p in [...localPlayers, ...toAdd]) {
      final entry = perPlayer[p];
      if (entry is! Map<String, dynamic>) continue;
      final incoming = <BoardSnapshot>[];
      for (final e in entry['snapshots'] as List<dynamic>? ?? const <dynamic>[]) {
        if (e is! Map<String, dynamic>) continue;
        try {
          incoming.add(BoardSnapshot.fromJson(e));
        } catch (_) {
          // 損毀 entry 跳過（同 loadSnapshots 的逐筆容錯）
        }
      }
      if (toAdd.contains(p)) {
        // 新玩家：stats／bestScores 整套匯入。
        final stats = entry['stats'];
        if (stats is Map<String, dynamic>) {
          try {
            await saveStats(GameStats.fromJson(stats), p);
          } catch (_) {
            // 損毀 → 留預設 stats
          }
        }
        final best = entry['bestScores'];
        if (best is Map<String, dynamic>) {
          final map = <String, int>{};
          for (final e in best.entries) {
            final size = int.tryParse(e.key);
            if (size != null && e.value is int) map[e.key] = e.value as int;
          }
          if (map.isNotEmpty) await _write(_key(Prefs.bestScores, p), jsonEncode(map));
        }
        if (incoming.isNotEmpty) await saveSnapshotsFor(p, incoming);
        r.snapshotsAdded += incoming.length;
      } else {
        // 既有玩家：stats／bestScores 跳過；快照只附加新的。
        final local = loadSnapshotsFor(p);
        final seen = {for (final s in local) '${s.name}@${s.savedAt.millisecondsSinceEpoch}'};
        final fresh =
            incoming.where((s) => seen.add('${s.name}@${s.savedAt.millisecondsSinceEpoch}')).toList();
        if (fresh.isNotEmpty) await saveSnapshotsFor(p, [...local, ...fresh]);
        r.snapshotsAdded += fresh.length;
        r.snapshotsSkipped += incoming.length - fresh.length;
      }
    }
    if (toAdd.isNotEmpty) {
      await _write(Prefs.players, jsonEncode([...localPlayers, ...toAdd]));
    }

    final historyRaw = decoded['gameHistory'] as List<dynamic>? ?? const <dynamic>[];
    final localHistory = loadHistory();
    final seenRows = {for (final h in localHistory) _historyKey(h)};
    final freshRows = <GameRecord>[];
    for (final e in historyRaw) {
      if (e is! Map<String, dynamic>) continue;
      try {
        final rec = GameRecord.fromJson(e);
        if (seenRows.add(_historyKey(rec))) freshRows.add(rec);
      } catch (_) {
        // 損毀列跳過
      }
    }
    r.historyAdded = freshRows.length;
    r.historySkipped = historyRaw.length - freshRows.length;
    if (freshRows.isNotEmpty) {
      final merged = [...localHistory, ...freshRows];
      while (merged.length > PrefsDefaults.gameHistoryLimit) {
        merged.removeAt(0);
      }
      await _write(Prefs.gameHistory, jsonEncode([for (final h in merged) h.toJson()]));
    }

    r.ok = true;
    // _write 只記最近一次落盤失敗（既有語意）；UI 端分開提示（H-3）。
    r.writeError = lastError;
    return r;
  }
}

/// 備份匯入結果。[ok]=false：解析／驗證失敗、零寫入，[error] 是原因；
/// [ok]=true：合併完成，[writeError] 非 null 表最後一次落盤失敗（資料已在記憶體快取，
/// 語意同 [GameStorage.lastError]）。
class BackupImportResult {
  bool ok = false;
  String? error;
  String? writeError;
  int playersAdded = 0;
  int playersMerged = 0;
  int snapshotsAdded = 0;
  int snapshotsSkipped = 0;
  int historyAdded = 0;
  int historySkipped = 0;
}
