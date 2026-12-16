# d2048 CHANGELOG

已完成事項的歸檔區（把 TODO.md 瘦成「只剩還沒做的事」）。
**`git log` 才是權威**，這裡只是保留當時的判斷與驗收數字，方便日後回溯「為什麼現在是這樣」。
新的完成紀錄加在最上面。

---
## 2026-12-15 快照清單對話框加寬：日期不再擠成兩列

用戶回報快照日期擠成兩列。實測寬度預算（430dp 手機）：預設 `insetPadding` 40 → dialog＝螢幕−80，
subtitle 欄只拿得到 **89px**；真實 Roboto 日期 ~116px、分數列 ~125px → 換行。

- **修法**（`SnapshotListDialog`）：`insetPadding` 水平 40→16（dialog＝螢幕−32）；內容上限
  `SizedBox` 340→420（寬螢幕用；8×8 快照的 mini board leading 達 89px）；`ListTile.horizontalTitleGap`
  16→8（預設兩頭共吃 32px）。430 寬 → subtitle **153px**；412 寬 → 135px（日期＋分數列皆一行）；
  320 窄機也從負寬（−21）變 43px。
- **測試**：`snapshot list dialog is wide enough for the date line (430dp phone)`——修前紅（89＜140，
  實測）、修後綠（153）。測試字體是 Ahem（方字）斷言不了列數，改斷言分配到的寬度。
- 驗收：`flutter analyze` No issues、`flutter test` **54/54**（原 53＋1）。

---
## 2026-12-15 review 殘留三條處置（H-5 fix＋測試；H-6／F-2 標註）；G-3 README；D 組調整

review.md（2026-11-11）的 H-5／H-6／F-2 三條在 2026-12-14 對帳時掉出（既沒修也沒記處置）——本輪全部處理；
另加 G-3 與用戶對 D 組的決定。

- **H-5（fix＋測試）** `_askPlayerName`：`await storage.addPlayer(name)` 後補 `if (!mounted) return;`——
  全檔唯一缺「await 後二次確認」的非同步路徑（`_switchPlayer`／`_saveSnapshot` 的慣例）。
  測試：首次啟動敲名字按 Save → 寫入卡進 `_GatedStore` 的 gate 時 `pumpWidget(SizedBox())` 拆畫面 → 放行後
  `takeException()` 為 null、且 Amy 照常進玩家清單（storage 不受畫面拆除影響）。修前紅實測過：
  `setState() called after dispose()`（stash 掉 lib 重跑）。
- **H-6（認了＋註解）** 跨午夜仍只改 `_seed`、不重掛 `_dailyRng`：「同 seed 同開局」管的是開局那兩顆，
  跨午夜續玩的局沿用自己出發時的亂數流，重掛反而把流位置歸零。行為不變、補註解。
  （原 review 連帶的「dailyBest 歸零」半已隨 2026-12-14 排行榜改造消失。）
- **F-2（標註）** `_restoreSnapshot` 刻意不回滾 `stats.maxTile`／`_gameMaxTile`：生涯記錄不隨 undo 消失，
  「先過 2048 再 undo」會留痕、里程碑也不會再慶賀一次。行為不變、補註解（review 原話「刻意或否則都好，請標註」）。
- **G-3** README Features 補齐：Daily challenge、per-player profiles、里程碑慶祝（1024／2048／4096）、
  文字／截圖分享；Build 節補 dependency pin 註記（`shared_preferences_android 2.4.28` ＋
  `path_provider_android 2.2.23`，committed 全域、正式版建置也含）。
- **D 組調整（2026-12-15 用戶決定）**：D-2 Semantics 不做（只有家人會用）→ 移入 TODO F-9；
  D-1 鍵盤、D-5 web 分享降低優先——目前 focus on Android，暫無出 Windows/Web 版的規劃。
- **review.md 刪除**（2026-12-15）：全 20 條（H-1…H-9、P-1…P-9、F-1／F-2）皆有處置記錄——修法／結案搬檔／
  F 表寫死／當場認了，全在本檔與 TODO.md；末三條本輪收掉。與 2026-11-10 兩份 REVIEW.md 先例一致（併入後刪）。
  TODO.md 兩處引用改時態。順帶留檔 F-2 最後一條未入帳 nit：**玩家無改名／刪除、玩家數無上限**
  （2026-12-15 現況仍成立；暫不立項——快照改名已在 2026-12-14 補上，玩家端哪天有需要再從這邊撿）。
- 驗收：`flutter analyze` No issues、`flutter test` 53/53（原 52＋1）。

---
## 2026-12-14 G-1／G-2 收尾＋D-3 深色對比＋D-4 遮罩 fit；兩筆 commit 訊息重寫

- **G-1**：`.gitignore` 加 `coverage/`（`flutter test --coverage` 的本機產物，跑一次就多一個未追蹤目錄）。
- **G-2**：刪 `android/app/build.gradle.kts` 的 Flutter 範本註解（TODO: Specify your own unique Application ID——
  applicationId 早就對了，純噪音）。
- **D-3**：三處硬編碼 `Colors.grey[700]`（Best／moves／底部滑動提示）改走 `colorScheme.onSurfaceVariant`——
  深色模式對比原本只有 3.02:1，低於 AA 正文 4.5；主題色深淺都跟得到。棋盤的 grey[400]/[300]
  刻意保留經典 2048 配色（補註解說明）。
- **D-4**：`_scrim`（過關／破局遮罩）內容包 `FittedBox(scaleDown)`——遮罩蓋在棋盤上（正方形、可能被擠矮），
  窄屏＋大字體時 28px 文字與按鈕可能溢出；與按鈕排／AppBar 標題同一處理。
- 測試：`body text uses theme color, not hardcoded grey (D-3)`——修前紅（`git stash` 實測）；
  `game over overlay is reachable on a narrow phone with large text (D-4)`——守門性質：320×640＋textScale 1.3
  的額度內容實際不溢出（修前也綠），價值在補上「之前沒有測試走過破局遮罩」的路徑，真風險判定留 D-6 實機。
- **commit 訊息重寫**（用戶明確同意換 hash）：`77175c1→b40aadf`（快照三行）、`874ba3f→be87382`（TODO 對帳）——
  訊息寫「2026-11-13」、實際發生於 2026-12-14；排行榜改造 `2c67ba5` 訊息沒有日期、未動。其間 descendant 的
  hash 也隨之位移（`393febe→3d58c2f`、`dafbb1f→8045f7c`、`365efe6→731af34`、本次修復 `f3f28ef`），舊歷史在 `refs/original/`。
- **APK 尺寸機制查明**（補 G-5② 記錄）：clean build 87.6 MB ≈ 83.6 MiB、增量 build（有改 Dart 程式碼時）110.4 MB ≈ 105 MiB——
  內容逐筆一致（532 個 entry 的 compressed size 全同），差的是 zip 死空間：增量打包就地替換 kernel_blob.bin、
  舊的 ~22.8 MB 資料塊沒被回收。純檔案大小、非內容回歸；尺寸敏感的記錄以 clean build 為準。
- 驗收：`flutter analyze` No issues、`flutter test` **52/52**、debug APK（arm64）✓。

---
## 2026-12-14 修 B-1（局數灌水）與 H-3（損毀提示壓掉寫入失敗）；H-1 認了＋註解

TODO 對帳時清掉最後兩個「數字／提示正確性」bug（B 組自此結案；H 組只剩 H-2）：

- **B-1 `stats.gamesPlayed` 無中生有**：`++` 本來住在 `_initializeGame` 裡——首次開 app、切到還沒存檔的玩家、
  Daily 來回切，每種都加一局，用戶一步沒動設定頁就顯示「已玩 1 局」。改成 `started` 參數：只有「真的開了一局」
  的呼叫點（New Game／Play Again／每日新的一天）才計；接續存檔與切玩家不計。
- **H-3 清單損毀提示壓掉寫入失敗**：`_notifySaveFailure` 本來用同一個 `_warnedSaveFailure` 擋「清單損毀」與「寫入失敗」
  ——啟動損毀提示噴過一次後，後來的寫入失敗全被無聲吞掉。修：`lastError` 只記**寫入**失敗
  （`loadPlayers()` 不再寫它，損毀由 `playersCorrupted` 負責）；UI 拆 `_warnedSaveFailure`／`_warnedListBroken`
  兩旗標、各管各的重設，寫入失敗優先於清單損毀。
- **H-1 活 stats 落盤**：照 TODO 傾向**認了**（不會崩、不會丢進度，只是統計偶爾跟盤面對不上）——
  `_persist` 加註解「stats 是活物件、落盤值是回呼執行當下的」，不加 6 行 copy 方法。
- **測試**（C-4 慣例：修前紅、修後綠）：新增「opening a fresh board does not count as a played game」
  （啟動 0 局 → New Game 1 → Daily 2）與「a save failure after the broken-list warning is not silenced」
  （損毀清單＋失敗 store，最終提示必須是 "Couldn't save"）。驗收：`flutter analyze` No issues、
  `flutter test` **50/50**、debug APK（arm64、clean build）87.6 MB ≈ 83.6 MiB ✓。
- **日期標籤校正**：先前兩筆 commit（77175c1 快照三行／874ba3f TODO 對帳）的訊息文字寫「2026-11-13」，
  實際工作發生於 **2026-12-14**（git 後設資料日期是對的；排行榜改造那筆 2c67ba5 訊息沒有日期、從未錯標）。
  本檔與 TODO.md 的標籤已校正；這兩筆訊息其後經用戶同意重寫（`77175c1→b40aadf`、`874ba3f→be87382`，
  hash 換了、舊歷史在 refs/original）。另：舊 G-5 記錄的「110 MiB」是增量 build 實測（clean build 為 83.6 MiB）——
  機制已查明（增量打包替換 kernel_blob 的 zip 死空間，詳見 2026-12-14 G／D 結案條），已在 TODO 已結案區修正。

---
## 2026-12-14 快照清單三行＋改名功能

用戶確認（2026-12-14）：快照列改三行；owner 取消（快照本來就按玩家存、看不到別人的——用戶原以為可以）；
日期獨立一行帶年；加改名。

- **列版面**：line1 名字（預設不變「月-日 時:分」）；line2 `Score: N · 4×4`（分數先、格數後）；
  line3 日期獨立一行、帶年 `2026-11-13 08:45`（原本是「月/日 時:分」擠在分數·格數同列）。
- **改名**：🗑 旁加 ✏️ → 沿用存檔對話框（`showSaveSnapshotDialog` 加可選 `title`、預填現名，
  標題「修改快照名稱」），只改標題——盤面／分數／日期不動；`SnapshotListDialog` 加 `onRename` 回呼，
  main.dart 改名與刪除共用同一個 `persist`（saveSnapshots＋失敗提示）。
- l10n：新增 `renameSnapshot` ×4 arb。
- **測試**：新增「snapshot rename updates the list and persists」（三行內容斷言＋落盤核對）。
  驗收：`flutter analyze` No issues、`flutter test` 48/48、debug APK（arm64）✓。

---
## 2026-12-14 排行榜改造：撤 Telegram 家庭榜、改本地逐局榜（期間×格數）＋設定頁版號 v1.1

用戶決定（2026-12-14）：不會天天很多人玩，daily 意義不大 → 取消每日／家庭排行榜；只留一座排行榜，
列上加日期、分期間（預設全部），按鈕沿用舊每日／家庭榜的冠軍（🏆）圖示。

- **撤 Telegram 家庭排行榜**：AppBar 按鈕、`FamilyLeaderboardDialog`、`_fetchTelegramGames`、頻道快取
  （`readCache`／`writeCache`／`telegram_cache` key）、`TelegramService.ranked()` 全移除。**自動送分與設定頁保留**
  （`fetchGames`／`parseGames` 仍被「測試」按鈕使用）；設定區標題从「Telegram 家庭排行榜」改成「Telegram」。
- **新本地逐局歷史** `game_history`（**全域**清單、非 per-player namespace——排行榜跨玩家排名）：
  `_publishGame()`（一局結束的鉤子）append 一筆 `{date, size, player, score}`，上限 `gameHistoryLimit=1000`、滿了丢最老；
  讀取逐筆容錯（同 snapshots）。daily 局的分數也進榜（一律 4×4）。
- **排行榜 dialog 改寫**：一局一列（rank／名字／日期／分數，Top 10、前 3 名粗體），兩列 `SegmentedButton`
  （都包 FittedBox 防溢出）：期間 今天／本週（週一）／本月／今年／全部（**預設全部**），格數 4×4~8×8（預設目前局格數）。
  舊「每玩家最高分一列」語意移除（`bestScores` 仍供遊戲中 Best 顯示）。
- **死碼清理**：`GameStats.dailyBest`／`lastDailyDate`（TODO B-2 隨之解消——「每日榜只記今天」的問題不存在了），
  `_toggleDaily`／`_afterMove` 的 daily 統計塊（跨午夜 `_seed = today` 行為保留）；l10n `dailyLeaderboard`、`notPlayed`；
  新增 `periodToday/Week/Month/Year/All` ×4 arb。
- **設定頁版號**：最下方加 `v1.1`（`settings_screen.dart` 的 `_appVersion`，改版本時與 pubspec 同步改）；
  pubspec `1.0.0+1` → `1.1.0+2`。
- **測試**：改寫 2 支舊榜測試（family 空狀態→本地榜空狀態；格數切換改種 history），新增「期間預設全部、Today 濾」
  測試、history 上限／損毀容錯測試；telegram_service_test 刪 `ranked`／快取 2 支。
  驗收：`flutter analyze` No issues、`flutter test` 47/47、debug APK（arm64）✓ ≈83.6 MiB。
  未驗證：真機版面（兩列五段按鈕 320 寬，FittedBox 兆底；測試環境是 Ahem 寬字體）、真實 Telegram 傳送。

---
## Telegram 家庭排行榜（TODO.md E）

- 新增 `lib/telegram_service.dart`：讀取公開頻道 `t.me/s/<頻道>` 的每日分數（匿名、免 token），以 Bot API `sendMessage` 送出分數（需設定 bot token，bot 須為頻道管理員）。
- 分數訊息格式 `d2048 daily <yyyyMMdd> <名字> <分數>`；日期取自訊息內容（送出者的本地日期），避開 UTC 與本地午夜不一致的問題。
- 每日排行榜會合併本機與頻道的今日分數；網路失敗時退回快取。
- 設定頁新增 Telegram 區塊（頻道、token、測試連線）；未設 token 時改用系統分享面板傳送分數。
- 偏離 TODO.md 的決定：HTTP 用 `dart:io` `HttpClient`（不加 `http` 套件）；無 token 模式用 `share_plus` 而非 `t.me/share/url` 深連結（不加 `url_launcher`）。
- Android 加 `INTERNET` 權限（release 必要）。
- 驗收：`flutter analyze` No issues、`flutter test` 45/45。未驗證：真實 Telegram Bot API 送出、真機 release 行為。

---
## 2026-11-11 Code review 修正（read-only review 15 項 → 修 13、驳回了 2）

第二輪 read-only review（報告未留檔，結論直接併入本檔）。**先記教訓**：review 用 `flutter test` 量到的「按鈕排溢出 184px／AppBar 標題溢出」是**假發現**——測試環境的字體是 Ahem（每個字元 14×14 方塊，比真機 Roboto 寬一倍），真機 Pixel 5 / Poco F5 實測不爆。排版類結論**只能用真機，或至少註明是測試字體測的**。

- **Must fix（資料遺失／崩潰）**
  - 玩家選單的「新增玩家」欄打**既有**名字 → `onAdd`（`addPlayer`）已同步把 `currentPlayer` 改掉，`_switchPlayer` 卻拿活值比對而 early-return → 畫面還是上一位的盤，下一手把 A 的棋盤寫進 `saved_game/B`（**B 的進度消失**）。實測重現：`saved_game/B` 被覆寫成 `ids 1,2 / score 11 / moves 4`。→ `_switchPlayer` 改與「開選單前的人」比對。
  - `players.dart` 兩個對白框的 `TextEditingController` 在 `await showDialog` 後馬上 dispose，退場動畫期間 TextField 還在樹上 →「Who's playing?」輸入名字按 Save 就 `used after being disposed`（加級聯 layout/scheduler assertion，整個遊戲畫面消失）。→ 改 `StatefulWidget`，在 `dispose()` 釋放（比照 `snapshots.dart`）。
  - 「You win!」／「Game Over!」**不是覆蓋層**：兩個 `Container(black54)` 是 body `Column` 的一列 → 沒蓋住棋盤、黑底出現在棋盤**下方**，還把 `Expanded` 的棋盤擠小。→ 改放 `Positioned.fill`，兩個遮罩抽成 `_scrim()`（順帶去重复）。**範圍定在棋盤自己的 Stack、不是 body**：第一版放 body 時 `ColoredBox` 吃掉所有點擊 → 破局後摸不到 Undo（遮罩只剩 Play Again）；只蓋棋盤則破局後「退一步」仍是出路，分享截圖也不會拍到黑底。守門：`win overlay…` 測試多一段「overlay 顯示中 tap Undo → overlay 消失」（用假造的全身遮罩驗過：不改就紅）。
  - 切玩家沒等 `_pending` → 在飛的寫入會落到換好的人 namespace。→ `setCurrentPlayer` 前 `await _pending`。
- **Should fix**
  - 玩家選單不能捲（`Column` 直排 `ListTile`）→ 玩家一多「新增」那列被擠出對白框。→ 清單改 `Flexible + ListView(shrinkWrap)`。
  - **Daily 局沿用「上次的格數」**（先開 8×8 再按 Daily → daily 變 8×8），家庭每日排行榜卻把不同格數的分數排在一起。→ daily 一律 4×4；回普通局時 `size` 改回 `settings.boardSize`。
  - 玩家名沒長度上限（使用者自己敲）：`addPlayer` 統一 trim + 限長 20（`PrefsDefaults.playerNameLimit`）+ 大小寫去重（'Amy'/'amy' 不變成兩位玩家），並**回傳實際玩家名**給選單去 pop（否則呼叫端拿原始大小寫去 `setCurrentPlayer`，會切到不存在的 namespace）。
  - CI 的 Codecov 那步永遠是空上傳（`flutter test` 沒 `--coverage` → `coverage/lcov.info` 根本不存在；action 預設 `fail_ci_if_error: false` 所以不会紅）。→ 加 `--coverage`。
- **Nice to have**
  - `history` 只進不出（8×8 長局記憶體線性成長）→ 上限 `_historyLimit = 200`，超過丢最老的；檢查點放在「這手成立」之後，被擋下的無效移動不會误删。
  - 跨午夜還在玩 daily → 分數记在昨天的 `lastDailyDate`。→ `_afterMove` 比對 `dailySeedFor(now)` 與 `_seed`，不同則這局改算今天。
  - 分享截圖的 3 張 `ui.Image` 沒 dispose（native 記憶體等 GC）→ 補 `.dispose()`。
  - AppBar 標題整排 `FittedBox(scaleDown)` + 玩家名 `maxWidth 160` + ellipsis；Undo/Redo/New Game/Daily 那排包 `FittedBox(scaleDown)`；分數區包 `Expanded`。（排版三項的**真實**觸發條件是窄螢幕 + 系統字體放大，不是 review 講的「一定爆」。）
  - 删死碼：l10n `switchPlayer`（4 個 arb + 產生檔，全案无人用）、`tileColor` 的 `case 0`。
- **測試**（+7，共 26）：`switching player from the list…`（正當路徑 regression guard）、`typing an existing name in the Add field…`（查畫面分數 **和** `saved_game/B` 的 tile id）、`player dialogs do not use a disposed controller`、`win overlay covers the board without shrinking it`（比對 overlay 前後棋盤 rect + 遮罩是否蓋住棋盤中心）、`daily game is always 4x4…`（數背景格）、`player picker stays usable with many players`（15 位）、`layout survives a narrow phone with large system text`（320×640 + textScale 1.3 + 21 字玩家名，`takeException()` 必為 null）。
  **驗收**：`git stash push -- lib/` 用**舊 lib + 新測試**跑 → 6 支新測試全紅；換回新 lib → 26/26 全綠；舊的 19 支一路都綠。
- 驗收：`flutter analyze` No issues、`flutter test` 26/26。

---
### 同日跟進：SharedPreferences 寫入失敗不再靜默

- `GameStorage` 原本 **4 份一模一樣的 `try/catch + debugPrint`**，外加 **3 個完全沒包 try 的裸寫入**（遷移、`players` 清單、`current_player`）——那三個异常會直接往上抛（例如 `_askPlayerName` 裡 `await storage.addPlayer` 炸掉）。→ 收敲成單一把 `_write(key, value)`，全案唯一的寫入入口，失敗記錄到 `GameStorage.lastError` + log，不往上抛（一個小遊戲不該因為存檔失敗而崩）。
- UI：`_persist` 的寫入鏈尾結尾呼叫 `_notifySaveFailure()`，失敗時 `ScaffoldMessenger` 提示一次（`_warnedSaveFailure` 旗標 → 同一場失敗不每步都噴；某次寫入成功會重設）。文案走 l10n：`saveFailed`（4 個 arb + 重跑 `flutter gen-l10n`）。
- **不做重試佇列**：`_persist` 每一步都把整份狀態重寫一次，下一手的成功寫入自然把失敗那次補回來；真正會丢進度的只有「一直失敗 + app 被殺」，所以比例當中的修法就是**告訴使用者**。（也不做：另存檔案備援／throw／每步彈 dialog／進背景 flush——`apply()` 本来就非同步落盤，Flutter 也沒有立刻落盤的 API。）
- **可測**：`_FailingStore extends InMemorySharedPreferencesStore` 只 override `setValue`（這個版本的介面是單一把 `setValue(valueType, key, value)`，`setString` 不是可 override 的方法）丟 `PlatformException`。測到三件事：store 裡仍是 seed 那份（`moves == 0`，真的没落盤）、UI 已經走到 `Moves: 2`（失敗發生在 `SharedPreferences` 改完記憶體快取**之後**，所以遊戲照玩）、雨步失敗只噴一颗 SnackBar。→ 新增 dev_dependency `shared_preferences_platform_interface: ^2.4.2`（test 用，版號跟 `pubspec.lock` 對齊；`setMockInitialValues` 用的是記憶體 store、永遠不會失敗，所以不能用它測這條）。
- 驗收：`flutter analyze` No issues、`flutter test` 27/27（拿掉 SnackBar 那行會讓新測試紅，驗過）、`flutter build apk --debug --target-platform android-arm64` OK。

---
### 同日跟進（下午）：A 組（會吃資料或會崩）6 項＋測試補齊 3 支

（2026-12-14 對帳補記：這批修復同日 14:51–16:46 落地，本條目上午寫完就沒跟上；hash 為憑。
A-6 的地基（`_write` 彙整＋`lastError`＋`_notifySaveFailure`）見前一小節。）

- **A-1** `8e0f106` `_persist` Future 鏈錯誤隔離：鏈尾加 `.catchError`——不隔離的話，鏈上拋一次、
  這次啟動後續的自動存檔回呼就永不執行（完全靜默）。
- **A-2** `2ce44b9` 自動存檔的玩家 key 排程當下定型：`_persist` 在排進鏈的當下 capture `currentPlayer`，
  防在飛的寫入換人後落到新人的 namespace。
- **A-3** `be3d4d0` `current_player` 不見時退回 `players.first`：否則所有讀寫落在 `<base>/`（尾巴一個 /），
  舊資料永遠讀不到、又沒有任何提示。
- **A-4** `88e98f0`＋`d6151af` players JSON 損毀 ≠「沒有玩家」：不蓋清單（舊玩家資料仍可達、
  `current_player` 仍看得到他），損毀期間 addPlayer 不新增也不換人（去重失去比對依據 → 幽靈玩家），
  原始字串保留留人工救回。
- **A-5** `1d94462` daily 破局 Play Again 回普通局：之前直接 `_initializeGame`，會沿用 daily 的
  4×4 與 seed 開一局普通的（與「Daily 沿用上次格數」同病因、不同路徑漏了）。
- **A-6（延伸）** `f5621db`＋`92c939b` `setString` 回 false 也算失敗（平台不擲例外、直接回報失敗的那種）；
  存快照失敗也要提示（之前只有 debugPrint，UI 裝作沒這回事）。
- **測試**：`5832ad3` 設定頁第一支測試（`settings_screen.dart` 覆蓋 0% → 100%）；`2e0c2c9` addPlayer 名字
  正規化（trim／20 字上限／大小寫去重）；`c6a6210` 破損玩家清單＋無存檔可接續情境。

---
## 2026-11-10 Code review 修正（REVIEW.md 14 項，review 檔已併入本檔刪除）

Read-only review（`REVIEW.md`，已刪）對 2026-11-10 功能 backlog commit（`a675834`）的 14 項發現：13 項全清、1 項半清（剩 class 合併，搬 TODO.md）。

- **Must fix**
  - Leaderboard dialog layout 崩潰（5 個 `RadioListTile` 放 `Row` → 無限寬 assert；debug 紅屏、release 渲染壞）→ 每個包 `Expanded`
  - Leaderboard 格數 picker 不 stick（`var size = initialSize` 在 `StatefulBuilder` builder 內，每次 rebuild 重設）→ 移出 builder
  - New Game 選目前尺寸無反應（`RadioGroup.onChanged` 只在 selection 改變時觸發）→ `groupValue: null`（每個 tap 都算改變；代價：目前尺寸不高亮）
- **Should fix**
  - Daily 後回不到普通局（Daily 替換記憶體狀態、只能重啟 app 拿回、New Game 會覆蓋普通存檔）→ Daily 按鈕改 Daily↔普通 toggle：切走前 `_persist` 目前局、再按切回（l10n 新增 `normal` ×4 語）
  - Daily 分數計入 per-size best 與 leaderboard（`_afterMove` 不看 mode）→ `if (mode == GameMode.normal && score > best)`
  - Share 截圖檔堆積 + web 炸（檔名帶 timestamp、`writeAsBytesSync` 在 UI thread、`dart:io` File 在 web throw）→ 固定檔名 `d2048_share.png` + `await writeAsBytes` + `kIsWeb` skip
  - 損毀存檔靜默丟 board（`loadSavedGame` catch 回 null 無 log，寫入路徑都有）→ 加 `debugPrint`
  - Leaderboard dialog 無測試（沒測的 dialog 正是會崩的那個）→ 新測試：開 leaderboard、tap 6×6、expect 6×6 欄
  - 每步兩個未 await 的寫入（fire-and-forget；app 被 kill 最後一步不落盤）→ `_persist` 串接寫入（`_pending.then`，依序落盤）
- **Nice to have**
  - `SavedGame.mode` 冗餘（key 已表達 mode）→ 刪欄位（保留 `seed`）、`_restoreSaved` 改收 mode 參數；舊存檔多出的欄位被 fromJson 忽略、照讀
  - Tile 序列化 5 份 → `_tilesToJson`/`_tilesFromJson`（`game_storage.dart`）+ `_tileData()`（`main.dart`）；**兩 class 合併未做**（見 TODO.md）
  - TODO.md 過時「470 行」數字 → 刪
  - Leaderboard row 兩 dialog 重複 → `_rankRow` helper
  - Share text 報 board 已不存在的 maxTile（`_gameMaxTile` undo 不回滾）→ 從 `tiles` 重算
- **測試修正**：daily／auto-resume 測試的「重啟」是假的——`pumpWidget` 同型別 widget 會保留 State（`initState` 不重跑），舊測試靠 State 沒被銷毀才過。改先 pump 空 widget 銷毀 State 再重開，才是真重啟。
- **Review 誤判一則**：review 的「undo 吃掉剛 spawn 的 tile」是 false positive——snapshot 在移動前拍，undo 還原移動前狀態（新 tile 消失、score 回滾）正是正確行為；測試 `expect(readBoard, equals(before))` 斷言的就是正確行為。已從 review 移除。
- 驗收：`flutter analyze` No issues、`flutter test` 18/18（原 17 + 新 leaderboard dialog）。

---
## 2026-11-10 功能 backlog 5 項：per-player／每日排行榜／里程碑慶祝／分享／本地排行榜

- **Per-player Profiles**（`lib/game_storage.dart`、`lib/widgets/players.dart`）：遊戲資料全部按玩家 namespace（`saved_game/<player>`、`saved_game_daily/<player>`、`snapshots/<player>`、`best_scores/<player>`、`stats/<player>`）+ `players`（name list）+ `current_player`。首次啟動輸入名字（placeholder 畫面 + dialog，取消可重按）；AppBar 玩家 chip（person icon + 名字）tap 切換／新增。遷移：舊全域 4 個 key 首次跑新 code 時搬進預設玩家 `"Player"` 並刪舊 key（`players` key 存在即跳過，只跑一次）。
- **家庭 Daily Leaderboard**（`GameMode.daily`、`dailySeedFor`）：seed = 本地日期（如 20261110）；daily 局用 `Random(seed)` → 全家同開局 2 格，走第一步後各自分岔（Wordle 式）；daily 局獨立存檔（`saved_game_daily/<player>`；`SavedGame` 加 `mode`/`seed` 欄位，舊存檔缺欄位預設 normal）；`GameStats` 加 `dailyBest`/`lastDailyDate`（新的一天重置）。Daily 按鈕開／接續今天的局；trophy 按鈕開排行榜（今日分數高→低，沒玩的排最後）。
- **里程碑慶祝**：本局最大方塊跨過 1024/2048/4096 → 全屏 scale-in + fade-out 動畫（1.5 秒、1.6 秒後自動消失、`IgnorePointer` 不擋過關 overlay 的按鈕）。
- **分享成績**（`share_plus` 13.3.1）：share 對話框 → 文字（玩家/score/best/moves/max tile）或 board 截圖（`RepaintBoundary` → PNG → temp file）。13.x 的 gradle 已相容 AGP 9 built-in Kotlin（10.x 無條件套 KGP 會被擋）。
- **本地排行榜**（`lib/widgets/leaderboards.dart`）：podium 按鈕，每格數 top 10（跨玩家，`bestScoreFor`），RadioGroup 切格數。
- **l10n**：14 個新字串（players/whoIsPlaying/yourName/addPlayer/add/switchPlayer/daily/dailyLeaderboard/leaderboard/notPlayed/noScores/share/shareText/shareScreenshot），4 個 arb + `flutter gen-l10n`。
- **Linux/aarch64 開發機 build 修復**：AGP 9 built-in Kotlin 下，新 plugin（shared_preferences_android 2.5.x、path_provider_android 2.3.x）走 jni → NDK（只有 x86-64 host）→ aarch64 編不了；舊 plugin（2.4.8）套 KGP 又被 AGP 9 擋。解法：pin「無 KGP 且無 jni」的最後版本 `shared_preferences_android 2.4.28` + `path_provider_android 2.2.23`（dNeko 同款模式，見 `~/dennys/AGENTS.md`）。
- 驗收：`flutter analyze` No issues、`flutter test` 17/17（原 11 + 新 6：遷移、per-player namespace、daily seed、daily 接續、里程碑、daily 排行榜）、`flutter build apk --debug --target-platform android-arm64` ✓ 83.5 MiB。

---
## 2026-11-10 Code review 修正（REVIEW.md 16 項全清，review 檔已併入本檔）

Read-only review（`REVIEW.md`，已刪）對 main + working tree 的 16 項發現，全部處理完。

- **Must fix**
  - 右/下方向方塊互相穿越（`_move` 對 right/down 改從目標邊收線，tile 順序才和 `_applyLine` 打包方向一致）
  - resume／載入快照後 tile id 碰撞（`_nextId` 每次啟動從 1 起 → `ValueKey` 重複；修法：還原後 `_syncNextId()`）
  - undo 過關那手 → `You win!` overlay 鎖死 board（`_Snapshot` 帶 `won`/`keepPlaying`）
  - 存檔格式變更靜默丟檔（`SavedGame.fromJson` 對 `moves`/`undoCount` 給預設值；`tiles`/`score`/`boardSize` 保留 hard cast）
  - 全部功能只在 working tree → checkpoint commit 先入版控
- **Should fix**
  - 測試補右/下合併規則（確定性棋盤 seed；原 merge 測試在 `Random(42)` 下初始兩方塊不同行、根本沒發生合併，是平凡通過）
  - undo 計數回滾（`_Snapshot` 帶 `moves`/`totalMerges`/`wins`；`best`/`maxTile` 是 high-water mark 不滾）
  - README 註明 arm64-only（x86-64 模擬器裝了開不起來）
  - CI 沒 keystore secrets 時 artifact 加 `-debugsigned` 後綴（debug 簽章每版簽名不同，不能覆蓋升級）
  - workflow 比對已作廢共用钥密碼改用 sha256 hash（明文不再進檔；11/9 已換鑰，純衛生）
  - 刪 dead `com/example/d2048/MainActivity.kt`（manifest 指 `com.dennys.d2048`）
  - `GameStorage` 四個 setter 加 try/catch（寫入失敗不再靜默）
- **Nice to have**
  - 4096+ 方塊四檔紅循環（原全部同色）
  - `Locale.fromSubtags(scriptCode:)` 取代 `Locale('zh','Hans')`（第二參是 region 不是 script）
  - `SettingsModel.load(prefs)` 傳入同一份 instance（main 不再多一次 `getInstance`）
  - 刪未引用的 `assets/icon/*.png`（mipmap 已 commit，source 在 git history 可找回）
- 驗收：`flutter analyze` No issues、`flutter test` 10/10（原 8 + 右/下合併；新方向測試對舊邏輯實測 fail）。
- 未做（依指示）：iOS/macOS/Linux/Windows 建置路徑、真機、CI 日志；dNeko/dHealth 的同一明文 literal（`dNeko/.github/workflows/github_action.yaml:99`、`dHealth/...:132`）。

---
## 2026-11-10 自動存檔、快照、最高分、過關、redo、震動、統計

- **自動存檔／接續**（`lib/game_storage.dart`）：每次狀態變更（移動／undo／redo／載入快照／新遊戲）fire-and-forget 存 `SavedGame`（boardSize/tiles/score/moves/undoCount/keepPlaying，不含 history）；`initState` 有存檔就 `_restoreSaved`（同一批 tile id、無 isNew/justMerged → 靜止渲染不播動畫），沒有才開新遊戲。
- **命名快照**（`lib/widgets/snapshots.dart`）：`BoardSnapshot{name, boardSize, tiles, score, savedAt}`；存快照對話框（預設名 M-D HH:MM）→ list 對話框（`MiniBoard` mini 格預覽 + tap 載入 + 🗑 刪除）。上限 `PrefsDefaults.snapshotLimit=50`，滿了 SnackBar 擋下。載入快照：board 原樣恢復、history/redo 清空、`keepPlaying=true`（不重播過關 overlay）。
- **最高分**：按格數分存（`bestScores` JSON map），header 顯示 `Best: N`。
- **過關偵測**：最大方塊 ≥2048 → `won=true` + overlay（You win! / Keep playing / New Game）；`keepPlaying` 後繼續玩。新過關時 `_afterMove` 把 `keepPlaying` 重置 false（載入快照的 keepPlaying=true 不會被舊值壓掉）。
- **步數**：`moves` 每次成功移動 +1，header 顯示。
- **redo**：`redoStack`；undo 把當前狀態 push 進 redo，新移動清空 redo；Undo/Redo 按鈕各自 disabled。
- **震動**（config，預設關）：`Prefs.haptics` + `SettingsModel.setHaptics` + 設定頁 SwitchListTile；合併時 `HapticFeedback.mediumImpact()`。
- **得分 +N 浮字**：`_gain`/`_gainKey`，`TweenAnimationBuilder`（key 變 → 重跑）600ms 上浮淡出。
- **統計**：`GameStats{gamesPlayed, wins, maxTile, totalMerges}`，設定頁底部顯示。
- **配色抽出**：`lib/tile_style.dart`（`tileColor`/`tileTextColor`），game board 與 MiniBoard 共用。
- l10n 新增 16 字串 ×4 語言（best/moves/redo/youWin/keepPlaying/saveSnapshot/loadSnapshot/snapshotName/noSnapshots/snapshotLimit/save/cancel/haptics/stats/gamesPlayed/wins/maxTile/totalMerges）。
- 坑：`showSaveSnapshotDialog` 若在 `showDialog` 回傳後立刻 `controller.dispose()`，pop 動畫還在用 controller → "TextEditingController was used after being disposed"。修法：對話框改 StatefulWidget，controller 由 State 持有、`dispose()` 時釋放。
- 坑：`SnapshotListDialog` 刪除時 `_items.removeAt(i)` 沒 `setState` → list 不重建。修法：`setState(() => _items.removeAt(i))`。
- 測試：`test/widget_test.dart` 8/8（原 4 個 + 自動接續、快照存/載/刪、過關 overlay、redo）。swipe helper 必須用顯式 `timeStamp:` 的 `moveTo`（tester 預設所有 event 蓋 t=0 → velocity 恆 0）；`readBoard` 從 AnimatedPositioned left/top 反推 row/col（cell 由 Stack 寬度算）。
- 驗收：`flutter analyze` No issues、`flutter test` 8/8。

---
## 2026-11-10 動畫、undo 計數、格數選擇、多國語言（比照 dHealth）

- **移動動畫**（`lib/main.dart`）：board 從 `List<List<int>>` + GridView 改成 tile 物件（`Tile`：穩定 id + row/col）+ `Stack` + `AnimatedPositioned`（150ms easeOut 滑動）+ `AnimatedScale`（新方塊 spawn 0→1、合併 pop 1→1.15→1）。邏輯狀態同步更新、動畫只追狀態，所以移動中再滑動 / undo 都只是 re-target，不會 queue。
  - 坑：`AnimatedPositioned` 沒 key 時按 index 配對 element，合併時方塊在 Stack children 裡從 live 區換到 removed 區會配錯 → 動畫從錯的位置起跳。修法：`key: ValueKey(t.id)`。
  - 坑：初始方塊 `isNew=true` 首幀 scale 0.01，若沒有 post-frame 把 flag 切回就永遠不可見 → `_initializeGame` 也要呼叫 `_resetTileFlagsAfterFrame()`。
- **undo 連按**：`_undo()` 是同步彈 snapshot（不排動畫 queue），連按 N 下 = 彈 N 個；history 空時按鈕 disabled。`test/widget_test.dart` 有連按 5 下（超過 history 深度）的測試。
- **undo 計數**：`undoCount` 每次成功 undo +1、新遊戲歸零，顯示在分數下方（`l.undoCount(n)` → "Undo ×n"）。
- **New Game 選格數**：對話框 RadioGroup 選 4×4–8×8（`PrefsDefaults.boardSizeOptions`），選完存 `settings.boardSize`（SharedPreferences）並開新遊戲；下次進 app 沿用。遊戲邏輯全部 N×N 化（`_applyLine`/`_target`/`_canMove`/`_addRandomTile`）。
- **title**：`MaterialApp.title` 與 AppBar 都改成 "2048"（原 "2048 Game"）。注意：`test/widget_test.dart` 的 `_tileCount` 因此改成只數 board（AspectRatio）內的文字，否則會把標題 "2048" 算成方塊。
- **多國語言 + 設定頁（比照 dHealth）**：`l10n.yaml` + `lib/l10n/app_{en,zh,zh_Hant,zh_Hans}.arb`（`app_zh.arb` 是 gen-l10n 要求的 base fallback，內容同 zh_Hant）→ `flutter gen-l10n` 產 `lib/generated/l10n/`（Hans/Hant 併在 `app_localizations_zh.dart`，與 dHealth 相同）。`lib/settings_keys.dart`（Prefs/PrefsDefaults）+ `lib/settings_model.dart`（`SettingsModel.load()`，language/theme/boardSize）+ `lib/widgets/settings_screen.dart`（語言、主題 dropdown，AppBar 齒輪進）。`Game2048App` 用 `ListenableBuilder` 包 `MaterialApp`，改語言/主題立刻生效。新增 deps：`flutter_localizations`、`intl ^0.20.3`、`shared_preferences ^2.5.6`（pubspec `generate: true`）。
- 驗收：`flutter analyze` No issues、`flutter test` 4/4（原 move+undo、連按 undo、合併規則對照參考實作、格數對話框）。

---
## 2026-11-10 CI signing + small cleanups (device checks still zero)

- `android/app/build.gradle.kts` already read `android/app/key.properties`, but CI never
  restored the secrets, so every CI release APK was debug-signed (new signature per build ->
  no in-place upgrade). Added the "Restore signing key" step, same shape as dNeko/dHealth
  minus their JCA preflight.
- `lib/main.dart`: one `_swipe` handler for both drag-end callbacks + `_mergeLine` shared by
  the four directions (the four copies each differed by one reversal). Net -88 lines.
  Verified `flutter analyze` clean, `flutter test` green.
- Note on a wrong review claim: a diagonal drag does NOT move twice -- the pan recognizer
  locks one direction (instrumented `_move` calls showed one per swipe), so the old
  double-handler code was correct. `test/widget_test.dart` C-1 keeps it that way.
- `pubspec.yaml`: dropped `cupertino_icons` (0 references).

---
## 2026-11-09 待辦：遷移到 Flutter Built-in Kotlin（d2048 / dNeko / dHealth 三案共同）（d2048 端已完成）
### d2048 已做（2026-11-09，hc terminal 實測）

只改了兩處：
1. `android/app/build.gradle.kts`：删掉 `id("org.jetbrains.kotlin.android")`（`kotlin { compilerOptions { jvmTarget } }` 留著，
   `settings.gradle.kts` 的 KGP 版號行也留著 —— FGP 還沒遷移的插件要用）。
2. `android/gradle.properties`：`android.builtInKotlin=false` → `true`（`android.newDsl` 維持 false，那是另一件事）。

**證明真的生效**（不能只看警告消失：警告是因為 app 自己宣告 KGP 才噴，FGP 在背後偷偷套 KGP 時它不噴）——
用 init script 探 `:app` 的 plugin 狀態：

```
builtInKotlin=true  → PROBE KGP_APPLIED=false   ← AGP 自己編 Kotlin
builtInKotlin=false → PROBE KGP_APPLIED=true    ← FGP 在背後套 KGP（逃生口）
```

本機驗过：`flutter analyze` No issues found、`flutter test` All tests passed、
`flutter build apk --debug --target-platform android-arm64` ✓ Built（73.6 MiB，與遷移前同大）。
**尚未驗**：release（AOT，本機出不了）→ 推上去讓 CI 跑，或在 Windows build 一次。

### AGP 要不要趁勢升到 9.5？（2026-11-09 決定：不升）

Flutter 3.47.9 自己的工具鏈就把範本版號硬編在 **AGP 9.1.0 / KGP 2.4.0**
（`flutter/packages/flutter_tools/lib/src/android/gradle_utils.dart:44-52`，`flutter create` 生出來的就是這兩個）。
也就是 9.1.0 是「Flutter 團隊幫你驗過」的那一版；搶先上 9.5 就是自己去當前人。
再加上 built-in Kotlin 之後 **Kotlin 編譯器是 AGP 內附的**，AGP 一動 Kotlin 就跟著動（#192167 就是这类版本錯位）。

要升的時機：① 升 Flutter 後範本改了版號；② 需要 AGP 的修正/新功能；③ Play 要求更新的 targetSdk。
升的時候：一案一案升、CI 當驗證、在有網路的機器上做（本機 gradle 快取只有 9.0.1/9.1.0）。


---

---

