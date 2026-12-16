import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../game_storage.dart';
import '../tile_style.dart';

/// mini board 預覽（快照 list 用）。
class MiniBoard extends StatelessWidget {
  final int size;
  final List<TileData> tiles;
  final double cell;

  const MiniBoard({super.key, required this.size, required this.tiles, this.cell = 10});

  @override
  Widget build(BuildContext context) {
    const gap = 1.0;
    final side = cell * size + gap * (size + 1);
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        children: [
          for (var i = 0; i < size * size; i++)
            Positioned(
              left: gap + (i % size) * (cell + gap),
              top: gap + (i ~/ size) * (cell + gap),
              width: cell,
              height: cell,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          for (final t in tiles)
            Positioned(
              left: gap + t.col * (cell + gap),
              top: gap + t.row * (cell + gap),
              width: cell,
              height: cell,
              child: Container(
                decoration: BoxDecoration(
                  color: tileColor(t.value),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 存／改名快照對話框：輸入名字，回傳名字（null = 取消或空）。
Future<String?> showSaveSnapshotDialog(BuildContext context, String defaultName, {String? title}) async {
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => _SaveSnapshotDialog(defaultName: defaultName, title: title),
  );
  return (name == null || name.isEmpty) ? null : name;
}

class _SaveSnapshotDialog extends StatefulWidget {
  final String defaultName;
  final String? title; // null = 預設「存快照」標題（存檔／改名共用）

  const _SaveSnapshotDialog({required this.defaultName, this.title});

  @override
  State<_SaveSnapshotDialog> createState() => _SaveSnapshotDialogState();
}

class _SaveSnapshotDialogState extends State<_SaveSnapshotDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.defaultName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title ?? l.saveSnapshot),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l.snapshotName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// 快照 list 對話框：tap 載入、✏️ 改名、🗑 刪除。
/// [onDelete]／[onRename] 收到改後的完整 list，由呼叫方負責持久化。
class SnapshotListDialog extends StatefulWidget {
  final List<BoardSnapshot> snapshots;
  final void Function(BoardSnapshot snapshot) onLoad;
  final void Function(List<BoardSnapshot> remaining) onDelete;
  final void Function(List<BoardSnapshot> renamed) onRename;

  const SnapshotListDialog({
    super.key,
    required this.snapshots,
    required this.onLoad,
    required this.onDelete,
    required this.onRename,
  });

  @override
  State<SnapshotListDialog> createState() => _SnapshotListDialogState();
}

class _SnapshotListDialogState extends State<SnapshotListDialog> {
  late final List<BoardSnapshot> _items = [...widget.snapshots];

  /// 改名：沿用存檔對話框（預填現名），只改標題——盤面／分數／日期不動。
  Future<void> _rename(int i) async {
    final l = AppLocalizations.of(context)!;
    final old = _items[i];
    final name = await showSaveSnapshotDialog(context, old.name, title: l.renameSnapshot);
    if (name == null) return;
    setState(() => _items[i] = BoardSnapshot(
          name: name,
          boardSize: old.boardSize,
          tiles: old.tiles,
          score: old.score,
          savedAt: old.savedAt,
        ));
    widget.onRename(_items);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      // 預設 inset 40 吃掉 80px 寬：手機上 subtitle 只拿得到 89px，日期（真實字體 ~116px）
      // 擠成兩列（用戶回報 2026-12-15）。收到 16＋ListTile 間距 16→8，430 寬時 subtitle 153px；
      // 上限 420 給寬螢幕（8×8 快照的 mini board Leading 達 89px）。斷言見測試「date line (430dp phone)」。
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(l.loadSnapshot),
      content: SizedBox(
        width: 420,
        child: _items.isEmpty
            ? Text(l.noSnapshots)
            : ListView.builder(
                shrinkWrap: true,
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final s = _items[i];
                  final d = s.savedAt;
                  return ListTile(
                    horizontalTitleGap: 8, // 預設 16 兩頭共吃 32px，這裡每一像素都貴
                    leading: MiniBoard(size: s.boardSize, tiles: s.tiles),
                    // 三行：名字／分數·格數／日期（帶年——快照可能放超過一年）。
                    title: Text(s.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${l.score}: ${s.score} · ${s.boardSize}×${s.boardSize}'),
                        Text('${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
                            '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: l.renameSnapshot,
                          onPressed: () => _rename(i),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            setState(() => _items.removeAt(i));
                            widget.onDelete(_items);
                          },
                        ),
                      ],
                    ),
                    onTap: () => widget.onLoad(s),
                  );
                },
              ),
      ),
    );
  }
}