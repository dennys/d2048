import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../generated/l10n/app_localizations.dart';
import '../game_storage.dart';
import '../settings_model.dart';
import '../telegram_service.dart';

/// 設定頁底部顯示的版號：改版本時與 pubspec.yaml 的 `version` 一起改
/// （執行期沒有不依賴套件讀版號的方式，不為這一行加 package_info_plus）。
const _appVersion = '1.2';

/// Telegram 自動送分設定：頻道（必填才啟用）、bot token（選填）、測試／同步按鈕。
class _TelegramSection extends StatefulWidget {
  final SettingsModel settings;
  final GameStorage storage;

  const _TelegramSection({required this.settings, required this.storage});

  @override
  State<_TelegramSection> createState() => _TelegramSectionState();
}

class _TelegramSectionState extends State<_TelegramSection> {
  late final TextEditingController _channel =
      TextEditingController(text: widget.settings.telegramChannel);
  late final TextEditingController _token =
      TextEditingController(text: widget.settings.telegramToken);
  bool _busy = false;

  @override
  void dispose() {
    _channel.dispose();
    _token.dispose();
    super.dispose();
  }

  /// 把欄位寫回設定；頻道格式錯誤時回傳 false 並留在原地。
  Future<bool> _commit() async {
    final l = AppLocalizations.of(context)!;
    final channel = TelegramService.normalizeChannel(_channel.text);
    if (channel == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.telegramInvalidChannel)));
      return false;
    }
    _channel.text = channel;
    await widget.settings.setTelegramChannel(channel);
    await widget.settings.setTelegramToken(_token.text.trim());
    return true;
  }

  Future<void> _test() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!await _commit() || !mounted) return;
    if (widget.settings.telegramChannel.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.telegramInvalidChannel)));
      return;
    }
    setState(() => _busy = true);
    String message;
    try {
      final token = widget.settings.telegramToken;
      final channel = widget.settings.telegramChannel;
      if (token.isNotEmpty) await TelegramService.getMeUsername(token);
      if (channel.isNotEmpty) await TelegramService.fetchGames(channel);
      message = l.telegramTestOk;
    } on TelegramException catch (e) {
      message = '${l.telegramTestFail}: $e';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// 跨機同步：抓頻道預覽頁的近期記錄（匿名、免 token），非破壞性合併進本地歷史。
  /// 去重／上限由 [GameStorage.mergeHistory] 顧；失敗時提示錯誤、零寫入。
  Future<void> _sync() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!await _commit() || !mounted) return;
    if (widget.settings.telegramChannel.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.telegramInvalidChannel)));
      return;
    }
    setState(() => _busy = true);
    String message;
    try {
      final games = await TelegramService.fetchGames(widget.settings.telegramChannel);
      final added = await widget.storage.mergeHistory([
        for (final g in games)
          GameRecord(date: g.date, size: g.size, player: g.player, score: g.score),
      ]);
      message = l.telegramSyncOk(added);
    } on TelegramException catch (e) {
      message = '${l.telegramSyncFail}: $e';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            l.telegramSection,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _channel,
                decoration: InputDecoration(labelText: l.telegramChannel, hintText: '@d2048_family'),
                onSubmitted: (_) => _commit(),
                onTapOutside: (_) => _commit(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _token,
                obscureText: true,
                decoration: InputDecoration(labelText: l.telegramToken),
                onSubmitted: (_) => _commit(),
                onTapOutside: (_) => _commit(),
              ),
              const SizedBox(height: 4),
              Text(l.telegramHelp, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : _sync,
                      child: Text(l.telegramSync),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _busy ? null : _test,
                      child: Text(l.telegramTest),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}

/// 匯入貼上對話框：controller 一定要在 dialog 自己的 dispose 釋放，不能在
/// [showDialog] 的 await 返回後立刻 dispose——pop 當下就 resolve，退場動畫
/// 期間 TextField 還挂在樹上（同 players.dart 的 [_PlayerNameDialog]）。
class _ImportPasteDialog extends StatefulWidget {
  const _ImportPasteDialog();

  static Future<String?> show(BuildContext context) => showDialog<String>(
        context: context,
        builder: (_) => const _ImportPasteDialog(),
      );

  @override
  State<_ImportPasteDialog> createState() => _ImportPasteDialogState();
}

class _ImportPasteDialogState extends State<_ImportPasteDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l.importBackup),
      content: TextField(
        controller: _controller,
        maxLines: 8,
        minLines: 3,
        decoration: InputDecoration(labelText: l.importHint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l.importBackup),
        ),
      ],
    );
  }
}

/// 備份與還原：匯出＝組 JSON 寫到 systemTemp 再分享（同截圖分享的路子，
/// 固定檔名不堆積）；匯入＝貼上 JSON → 非破壞性合併（邏輯全在 [GameStorage]）。
class _BackupSection extends StatefulWidget {
  final GameStorage storage;

  const _BackupSection({required this.storage});

  @override
  State<_BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<_BackupSection> {
  bool _busy = false;

  Future<void> _export() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      final path = '${Directory.systemTemp.path}/d2048-back-'
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
      await File(path).writeAsString(widget.storage.exportBackupJson());
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.exportBackupDone)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final pasted = await _ImportPasteDialog.show(context);
    if (pasted == null || pasted.isEmpty || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.storage.importBackup(pasted);
    if (!mounted) return;
    setState(() => _busy = false);
    final String message;
    if (!result.ok) {
      message = '${l.importFailed}: ${result.error}';
    } else if (result.writeError != null) {
      message = '${l.importWriteFailed}: ${result.writeError}';
    } else {
      message = l.importResult(
        result.playersAdded,
        result.snapshotsAdded,
        result.historyAdded,
        result.snapshotsSkipped + result.historySkipped,
      );
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            l.backupSection,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.backupHelp, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(onPressed: _busy ? null : _export, child: Text(l.exportBackup)),
                    const SizedBox(width: 8),
                    TextButton(onPressed: _busy ? null : _import, child: Text(l.importBackup)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}

/// 設定頁（比照 dHealth 的 SetupScreen）：語言、主題、震動、Telegram、統計、備份。
class SettingsScreen extends StatelessWidget {
  final SettingsModel settings;
  final GameStorage storage;
  final GameStats? stats;

  const SettingsScreen({super.key, required this.settings, required this.storage, this.stats});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              l.language,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            dense: true,
            title: Text(l.language),
            subtitle: DropdownButton<String>(
              value: settings.language,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: 'system', child: Text(l.followSystem)),
                DropdownMenuItem(value: 'en', child: Text(l.english)),
                DropdownMenuItem(value: 'zh_Hant', child: Text(l.traditionalChinese)),
                DropdownMenuItem(value: 'zh_Hans', child: Text(l.simplifiedChinese)),
              ],
              onChanged: (value) => value != null ? settings.setLanguage(value) : null,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              l.theme,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            dense: true,
            title: Text(l.theme),
            subtitle: DropdownButton<String>(
              value: settings.theme,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: 'system', child: Text(l.system)),
                DropdownMenuItem(value: 'light', child: Text(l.light)),
                DropdownMenuItem(value: 'dark', child: Text(l.dark)),
              ],
              onChanged: (value) => value != null ? settings.setTheme(value) : null,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              l.haptics,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            dense: true,
            title: Text(l.haptics),
            value: settings.haptics,
            onChanged: settings.setHaptics,
          ),
          const Divider(),
          _TelegramSection(settings: settings, storage: storage),
          if (stats != null) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                l.stats,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(dense: true, title: Text(l.gamesPlayed), trailing: Text('${stats!.gamesPlayed}')),
            ListTile(dense: true, title: Text(l.wins), trailing: Text('${stats!.wins}')),
            ListTile(dense: true, title: Text(l.maxTile), trailing: Text('${stats!.maxTile}')),
            ListTile(dense: true, title: Text(l.totalMerges), trailing: Text('${stats!.totalMerges}')),
          ],
          const Divider(),
          _BackupSection(storage: storage),
          // 版號：設定頁最下面。
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Center(
              child: Text(
                'v$_appVersion',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}