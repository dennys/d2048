# d2048 TODO

慣例：一個待辦一段，寫清「檔案:行」與「為什麼現在是這樣」；**做完就搬到 `CHANGELOG.md`**（`git log` 才是權威）；
**每一支 fix commit 都附一支「會復現那個 bug」的測試**（`cfb06e1` 先例：附 7 支；`readBoard` 從 `AnimatedPositioned` 反推棋盤、`_FailingStore` 連「UI 已走到第 2 步但 store 裡仍是 moves:0」都驗到）。

> **2026-11-11 重整**：全案 read-only review（明細在 `review.md`）的發現全部併入本檔；原本重複的
> Built-in Kotlin 那 60 行背景**已刪**（同樣的內容與證據早在 `CHANGELOG.md:160-190`）。
> 新規格 E（Telegram 家庭排行榜）是這輪討論的結論，附實測依據（E 的讀取面 2026-11-13 已撤，見 E 節現況註記）。

> **2026-11-13 重整**：排行榜改造後逐項對過現行程式碼——A 組（A-1…A-6）、C-1…C-3、G-4、G-5 全數做完或遭推翻，
> 搬「已結案」；E 節讀取面撤掉、只留「必守的三條」給送分面。明細見「已結案」首條。

## 狀態總覽

| 組 | 項 | 一句話 |
|---|---|---|
| **B 榜上數字的誠信** | 1 | 統計灌水 |
| **D 體驗與無障礙** | 6 | 含原本那條實機確認 |
| **F 明確不做** | 8 | 寫死，別每輪再問一次 |
| **G 收尾 nit** | 3 | .gitignore、gradle 註解、README features |
| **H 今日修復復盤** | 3 | A-1…A-6 那輪判斷「不值得當天做」的三項，影響範圍已查清 |

---

# B 榜上數字的誠信

## B-1 `stats.gamesPlayed` 會無中生有

* **檔案**：`lib/main.dart:187`（`stats.gamesPlayed++` 在 `_initializeGame` 裡）
* **為什麼現在是這樣**：`_initializeGame` 也會由 **Daily↔Normal 切換**（`:469`／`:495`）、**New Game**（`:735`）、
  **切到一個還沒有存檔的玩家**（`_loadForCurrentPlayer` `:134`）觸發。
  新玩家第一次打開 app、一步沒動，設定頁就顯示「已玩 1 局」；反覆切玩家就一直加。統計是給家人看的，這種數字最傷信任。
* **做法**：把 `++` 從 `_initializeGame` 挪到「真的開了一局」的呼叫點（New Game／Play Again／每日新的一天）。

---

# D 體驗與無障礙

* **D-1 鍵盤控制（方向鍵）**——desktop/web **現在完全不能玩**。`_swipe` 已經是單一把 handler，
  只要 `GameScreen` 加 `Focus` + `onKey` 對到 `Direction` 即可。**backlog 裡唯一還值得做的兩個之一。**
* **D-2 Semantics**——方塊與棋盤無語意標籤（螢幕閱讀器讀到的是無意義的 Stack）。
* **D-3 深色模式對比不足**——`Colors.grey[700]`（`main.dart:949, 952, 1080`）實算對比 **3.02:1**，
  低於 AA 正文門檻 4.5。改用 `Theme.of(context).colorScheme.onSurfaceVariant` 這類**已有**的顏色，
  不要自己算色。棋盤／格子也用死死的 `grey[400]/grey[300]`——若「黑底貼一張淺色棋盤」是刻意保留經典配色，
  **寫一行註解**，否則會被當成 bug 回報。
* **D-4 遮罩內容沒做 fit**——`_scrim`（`main.dart:815`）是 `Column`（文字 28px ＋按鈕），
  但同一輪已把按鈕排與 AppBar 標題包了 `FittedBox(scaleDown)`。棋盤是正方形、可能被擠矮，
  `textScale 1.3` ＋較長本地字串有 RenderOverflow 風險，而新測試不會進到 game over → 這條路徑無人守。
* **D-5 web 分享靜默**——`_shareScreenshot()` 在 `kIsWeb` 直接 return，按了完全沒反應。
* **D-6 窄螢幕 ＋系統大字體的實機確認**（原 2026-11-11 那條，保留原文）
  > 那輪 review 報的「按鈕排／AppBar 標題溢出」是 `flutter test` 的 Ahem 字體（每字元 14×14 方塊，
  > 比真機 Roboto 寬一倍）量出來的假數字，真機 Pixel 5／Poco F5 實測不爆。已防呆：四按鈕排與 AppBar 標題
  > `FittedBox(scaleDown)`、分數區 `Expanded`、玩家名 `maxWidth 160` ＋限長 20；測試
  > `layout survives a narrow phone with large system text`（320×640 + textScale 1.3）用的是**測試字體**，
  > 比真機嚴格但不等於真機。
  **做法**：debug 版裝到機型最小的那支（≤360dp），系統字體調到最大，玩一局看 Undo/Redo/New Game/Daily 與
  AppBar 玩家名有沒有黃黑條紋；有的話把 `FittedBox` 那兩處換成可捲的 `SingleChildScrollView`。

---

# E 送分必守的三條（洩漏只可能從這裡來）

> 原本 E 是「Telegram 家庭排行榜」規格，實作過（`c2cc0e4`／`be45572`）後**讀取面 2026-11-13 依用戶決定撤回**：
> 排行榜改本地逐局歷史（期間×格數，見 CHANGELOG「排行榜改造」條）；頻道保留當送分存檔（自動送／手動補送／測試按鈕）。
> 當時的架構、實測依據與驗收記錄不再留檔——git log 與 CHANGELOG 才是權威。
> **「必守的三條」對送分面仍然有效**——`settings_keys.dart` 註解與 F-5 還引它。

1. **token 在 URL 的 path 裡**（`api.telegram.org/bot<TOKEN>/sendMessage`）→ **別 log 請求 URL**，
   要 log 就 log `ok`／`description`。這是本設計唯一實際存在的洩漏路徑（不是 git、也不是 APK：
   token 執行期才填，APK 裡根本沒有）。
2. token **不進**任何既有輸出：`_shareText` 的文字、`_shareScreenshot` 的圖、錯誤訊息都不能含它。
3. SharedPreferences 存明碼就好——**不要**引入 secure storage／keychain plugin（原生依賴 → 撞 jni 那條；
   保護對象是「一個只能往你家頻道貼分數的 bot」）。

---

# F 明確不做（寫死，別每輪再問一次）

| # | 事項 | 決定與理由 |
|---|---|---|
| **F-1** | `SavedGame`／`BoardSnapshot` class 合併（原 2026-11-10 那條「finding 11 剩半」） | **won't fix**。兩邊 JSON key 不同、合併要一堆 optional、可讀性變差；序列化去重已完成（`_tilesToJson`／`_tilesFromJson`），剩下的純自我修飾、零使用者價值 |
| **F-2** | 計時／解謎模式、成就徽章、音效 | **不做**。家庭版 2048，不會有人用。backlog 裡只剩 D-1 鍵盤 ＋ D-2 無障礙值得做 |
| **F-3** | 全球排行榜／雲端同步（需後端） | **不做**。（原本由「被 E 取代」——E 讀取面 2026-11-13 已撤、跨機排行榜不存在，Telegram 頻道只剩送分存檔——但結論不變。）真要做也絕不是 Firebase/Supabase：原生依賴 → aarch64 開發機 debug build 當場死，且 key 得編進 public repo 的 app |
| **F-4** | 反作弊（undo 可刷分、seed 只保證同開局） | **不做**。`_historyLimit=200` 步 undo ⇒ 滑錯就 Undo、零成本；榜本來就是家庭內誠信制。（原理由的 `dailyBest` 取 max 隨每日排行榜 2026-11-13 移除；原本打算「榜標題註明誠信制」從未做，現行標題就是「排行榜」，也不再加。） |
| **F-5** | secure storage／keychain | 見 E「必守的三條」第 3 點 |
| **F-6** | 跨機的「一台當計分板（hub）」方案 | **不做**。（原本由「被 E 取代」——E 讀取面 2026-11-13 已撤——但結論一樣：榜在本地，不需要專門一台當計分板、也不需要任何人記得貼。） |
| **F-7** | release signing key 備份 | **非專案問題**（release 在另一台 build，本機只 dev）。但記著：`~/dennys/AGENTS.md` 講的 `~/backups/dNeko-signing-20261109/` **路徑已不存在**，而 d2048 `README` 說 keystore「與 dNeko／dHealth 共用」、dHealth 自己的說明卻說它有獨立 `dhealth.keystore` → 三處矛盾，**要修是改文件，不是改碼** |
| **F-8** | `tileColor(0)` 的行為 | **不動**。`case 0:` 被刪後 `tileColor(0)` 會落到 `default` 回傳紅色；今天沒人會傳 0（背景格是另外畫的），所以**不是 bug**，但那 2 行刪除換到的價值是 0。真想動就恢復 `case 0` |

---

# G 收尾 nit（撿起來就順手）

* **G-1** `.gitignore` 加 `coverage/`——CI 现已 `flutter test --coverage`，本機跑一次就多一個未追蹤目錄
  （已 `git check-ignore` 確認目前**沒**被 ignore）。
* **G-2** `android/app/build.gradle.kts:22` 還留著 Flutter 範本的 `// TODO: Specify your own unique Application ID`，
  但 `applicationId` 早就對了 → 純噪音。
* **G-3** `README.md` Features 還缺：per-player profiles、Daily、分享、里程碑慶祝**都沒寫**（排行榜兩項 2026-11-13 已補）。
  順帶補一句「正式版也含 `shared_preferences_android 2.4.28` ＋ `path_provider_android 2.2.23` 這兩個 pin 舊版」（見下）。

---

# H 今日修復（A-1…A-6）留下的三項（2026-11-11 復盤）

都是當時判斷「今天不做」的，不是模糊擔憂：每項都實際跑過實驗確認影響範圍。

* **H-1** `_persist()` capture 了棋盤，卻把**活的** `GameStats` 交進鏈（`lib/main.dart:443-460`）。
  * **為什麼現在是這樣**：`game` 是呼叫當下建好的快照，`stats` 卻是同一個可變物件，`toJson()`
    在回呼執行當時才讀。鏈可能晚幾個 microtask 才跑（平台寫入 1–5 ms，8×8 長局或磁碟將滿時更慢），
    中間插入 `_undo()` 就會把 `stats.totalMerges`／`wins` 回滾（見 `_restoreSnapshot`）→
    落盤的兩把 key 變成「回滾後的統計 + 回滾前的盤」。
  * **代價**：不會崩、不會丟進度，只是統計數字偶爾跟盤面對不上。正常滑動速度打不滿這個窗口。
  * **做法**：要嘛 `saveStats(stats.copy(), player)` + 一個 6 行的 copy 方法；**要嘛認了**，
    在 `_persist` 寫一句「stats 是活的，落盤值是執行當下的」。**我傾向後者**（6 行換來的是沒人會看見的精度）。

* **H-2** 測試裡四支幾乎一樣的 store（`test/widget_test.dart:17-68`：`_FailingStore`／`_ThrowOnceStore`／
  `_FalseStore`／`_GatedStore`，共 52 行）。
  * **做法**：收成一支 `_BadStore(super.data, {this.throwOnCall = -1, this.returnValue = true, this.gate})`，
    `setValue` 五行搞定，約 **省 38 行**。
  * **現在別收**：類別名就是把「模擬哪種失敗」寫在測試名裡，收起來後意圖要靠參數名撐。
    **觸發條件 = 出現第五支時再收。**

* **H-3** 玩家清單損毀 **+** 之後又真的寫不進去 → 只有啟動那一句「清單壞掉」，後來的存檔失敗
  **半句都沒有**（`lib/main.dart:466-481`，`shortcut:` 已標那條）。
  * **為什麼現在是這樣**：`playersCorrupted` 是永久狀態，而提示只有一個 `_warnedSaveFailure` 旗標；
    啟動噴過一次之後，`_notifySaveFailure` 的早回（`lastError == null && !playersCorrupted`）永遠不重設它
    → 後來的寫入失敗被一起壓住。
  * **做法**（約 3–4 行）：`lastError` 只記**寫入**失敗（照它自己的文件），`loadPlayers()` 不再寫
    `lastError`（`game_storage.dart:218`）；提示拆兩個旗標（`_warnedSaveFailure`／`_warnedListBroken`），
    各管各的重設，寫入失敗那句優先。
  * **坑**：**別用「`lastError != null` 就講寫入失敗」偷懶判別** —— `loadPlayers()` 也會寫 `lastError`，
    那樣一判就把「清單壞掉」講成「存不進去」。先把它拿乾淨，判別才會對。

---

# 已結案（記錄，別再開）

* **2026-11-13 TODO 對帳重整**（純文件）：A-1…A-6 全數已完成——`8e0f106`（`_persist` 鏈隔離）、`2ce44b9`（玩家 key 排程當下定型）、
  `be3d4d0`（`current_player` 不見退回 `players.first`）、`88e98f0`＋`d6151af`（players 損毀不歸零、不造幽靈玩家）、
  `1d94462`（Daily 破局 Play Again 回普通局）、`f5621db`＋`92c939b`（寫入失敗不靜默、setString false 也算失敗），測試全在；
  C-1…C-3 已完成（`5832ad3` 設定頁測試、`2e0c2c9` addPlayer 正規化、`c6a6210` 損毀清單測試等）；
  G-4 已完成（`1.1.0+2` ＋ CHANGELOG ＋ 設定頁顯示 v1.1，比原本提的 lazy 版多做顯示）。C-4（fix commit 附復現測試）是慣例不是待辦 → 併進檔首慣例行。
* **G-5 結案（② 本身講錯）**：① 備份路徑——AGENTS.md 已改寫（「開發機上一把鑰都沒有、鑰在 Windows 機＋GitHub secrets」）；
  ③ jni pin 結論——AGENTS.md「Dependency pins」已寫「唯一解是 pin」。② 聲稱「AGENTS.md 的 ≈83 MiB 過時、實測 110 MiB」：
  **2026-11-13 複測 debug APK（arm64）＝ 87,620,245 B ≈ 83.6 MiB**，AGENTS.md 是對的、110 MiB 未再現
  （下面 jni 條的「110 MiB」是當時的歷史記錄，不改寫歷史，只在這裡註記遭推翻）。
* **E Telegram 家庭排行榜（讀取面）**：實作過（`c2cc0e4`／`be45572`）→ 2026-11-13 依用戶決定撤回（不會天天很多人玩、daily 意義不大），
  排行榜改本地逐局歷史（CHANGELOG「排行榜改造」條）。只留「必守的三條」在 E 節給送分面；架構／實測／驗收記錄以 git log 與 CHANGELOG 為準。
* **jni on aarch64 主機**：pin（`shared_preferences_android 2.4.28` ＋ `path_provider_android 2.2.23`）
  就是**唯一解**，不是權宜之計。HEAD 實測：`flutter build apk --debug --target-platform android-arm64`
  **通過**、3.4 s、110 MiB，`pubspec.lock` **無 jni**（share_plus 13.3.1 這版不吃 jni）。規則見 AGENTS.md「Dependency pins」。
* **Codecov**：`CODECOV_TOKEN` 已設 → 原 review 的 P-7 不成立。（`flutter test --coverage` 已補，lcov 不再空上傳。）
* **`dependency_overrides` 維持 committed 全域**：d2048 是唯一做完 Built-in Kotlin 的案，
  `shared_preferences_android 2.4.8` 會在 configuration 就被 AGP 9 擋 → **不是純主機限制**，
  搬進 gitignored 反而讓 CI 直接紅。只在 README 標一句（G-3）。
* **Built-in Kotlin 遷移**：已完成；證據（`PROBE KGP_APPLIED` 與「AGP 不升 9.5」的決定）在
  `CHANGELOG.md:160-190`——原 TODO 那 60 行背景與之重複，故刪。
* **詳細 review 依據**：`review.md`（2026-11-11，read-only，一個檔案都沒改）。
  實測过：`analyze` 全淨、`flutter test` 27/27、coverage 72.5%、`gen-l10n` 零 diff、4 支 arb 各 51 key 無脫節、`git status` 乾淨。
