# d2048 TODO

慣例：一個待辦一段，寫清「檔案:行」與「為什麼現在是這樣」；**做完就搬到 `CHANGELOG.md`**（`git log` 才是權威）；
**每一支 fix commit 都附一支「會復現那個 bug」的測試**（`cfb06e1` 先例：附 7 支；`readBoard` 從 `AnimatedPositioned` 反推棋盤、`_FailingStore` 連「UI 已走到第 2 步但 store 裡仍是 moves:0」都驗到）。

> **2026-11-11 重整**：全案 read-only review 的發現全部併入本檔（明細曾在 `review.md`，2026-12-15 處置完畢後刪除）；原本重複的
> Built-in Kotlin 那 60 行背景**已刪**（同樣的內容與證據在 CHANGELOG「2026-11-09」條）。
> 新規格 E（Telegram 家庭排行榜）是這輪討論的結論，附實測依據（E 的讀取面 2026-12-14 已撤，見 E 節現況註記）。

> **2026-12-14 重整**：排行榜改造後逐項對過現行程式碼——A 組（A-1…A-6）、C-1…C-3、G-4、G-5 全數做完或遭推翻，
> 搬「已結案」；E 節讀取面撤掉、只留「必守的三條」給送分面。明細見「已結案」首條。

## 狀態總覽

| 組 | 項 | 一句話 |
|---|---|---|
| **D 體驗與無障礙** | 3 | D-1／D-5 降低優先（focus Android）；剩 D-6 實機確認是 active |
| **F 明確不做** | 9 | 寫死，別每輪再問一次（F-9＝Semantics，2026-12-15 新增） |
| **H 復盤遺留** | 1 | H-2 測試 store 重複（觸發＝出現第五支時收） |

---

# D 體驗與無障礙

> **2026-12-15 優先序調整（用戶決定）**：目前 focus on Android、沒有出 Windows/Web 版的規劃 →
> D-1、D-5 降低優先；D-2（Semantics）決定不做 → 併入 F-9。active 的只剩 D-6（實機確認）。

* **D-1 鍵盤控制（方向鍵）**——desktop/web **現在完全不能玩**。`_swipe` 已經是單一把 handler，
  只要 `GameScreen` 加 `Focus` + `onKey` 對到 `Direction` 即可。**2026-12-15 降低優先**（無 Win/Web 出版規劃；
  原本「值得做的兩個之一」，另一個 D-2 已併入 F-9）。
* **D-5 web 分享靜默**——`_shareScreenshot()` 在 `kIsWeb` 直接 return，按了完全沒反應。**2026-12-15 降低優先**（同 D-1 理由）。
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

> 原本 E 是「Telegram 家庭排行榜」規格，實作過（`c2cc0e4`／`be45572`）後**讀取面 2026-12-14 依用戶決定撤回**：
> 排行榜改本地逐局歷史（期間×格數，見 CHANGELOG「排行榜改造」條）；頻道保留當送分存檔（自動送／手動補送／測試按鈕）。
> **2026-12-15 讀取面以新形式回歸**：設定頁「同步」按鈕把頻道近期對局合併進本地 `game_history`（跨機歷史同步；無 daily、手動觸發、非破壞性合併＋解析守衛）。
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
| **F-3** | 全球排行榜／雲端同步（需後端） | **不做**。（原本由「被 E 取代」——E 讀取面 2026-12-14 已撤；2026-12-15 以「跨機歷史同步」回歸（抓頻道預覽頁、無後端），仍非雲端同步方案——結論不變。）真要做也絕不是 Firebase/Supabase：原生依賴 → aarch64 開發機 debug build 當場死，且 key 得編進 public repo 的 app |
| **F-4** | 反作弊（undo 可刷分、seed 只保證同開局） | **不做**。`_historyLimit=200` 步 undo ⇒ 滑錯就 Undo、零成本；榜本來就是家庭內誠信制。（原理由的 `dailyBest` 取 max 隨每日排行榜 2026-12-14 移除；原本打算「榜標題註明誠信制」從未做，現行標題就是「排行榜」，也不再加。） |
| **F-5** | secure storage／keychain | 見 E「必守的三條」第 3 點 |
| **F-6** | 跨機的「一台當計分板（hub）」方案 | **不做**。（原本由「被 E 取代」——E 讀取面 2026-12-14 已撤——但結論一樣：榜在本地，不需要專門一台當計分板、也不需要任何人記得貼。） |
| **F-7** | release signing key 備份 | **非專案問題**（release 在另一台 build，本機只 dev）。但記著：`~/dennys/AGENTS.md` 講的 `~/backups/dNeko-signing-20261109/` **路徑已不存在**，而 d2048 `README` 說 keystore「與 dNeko／dHealth 共用」、dHealth 自己的說明卻說它有獨立 `dhealth.keystore` → 三處矛盾，**要修是改文件，不是改碼** |
| **F-8** | `tileColor(0)` 的行為 | **不動**。`case 0:` 被刪後 `tileColor(0)` 會落到 `default` 回傳紅色；今天沒人會傳 0（背景格是另外畫的），所以**不是 bug**，但那 2 行刪除換到的價值是 0。真想動就恢復 `case 0` |
| **F-9** | 無障礙 Semantics（螢幕閱讀器標籤，原 D-2） | **不做**（2026-12-15 用戶決定：只有家人會用，無螢幕閱讀器需求）。方塊／棋盤語意標籤、事件播報都不做 |

---

# H 今日修復（A-1…A-6）留下的復盤項（2026-11-11）

都是當時判斷「今天不做」的，不是模糊擔憂：每項都實際跑過實驗確認影響範圍。
（2026-12-14：H-1／H-3 已結案搬下，只剩 H-2。）

* **H-2** 測試裡四支幾乎一樣的 store（`test/widget_test.dart:17-68`：`_FailingStore`／`_ThrowOnceStore`／
  `_FalseStore`／`_GatedStore`，共 52 行）。
  * **做法**：收成一支 `_BadStore(super.data, {this.throwOnCall = -1, this.returnValue = true, this.gate})`，
    `setValue` 五行搞定，約 **省 38 行**。
  * **現在別收**：類別名就是把「模擬哪種失敗」寫在測試名裡，收起來後意圖要靠參數名撐。
    **觸發條件 = 出現第五支時再收。**

---

# 已結案（記錄，別再開）

* **2026-12-15 review 殘留三條處置＋G-3＋D 組調整**：H-5 `_askPlayerName` 補 await 後二次 mounted 確認
  （fix＋一支修前紅修後綠的復現測試，全suite 53 支）；H-6 跨午夜 `_dailyRng` 認了（補註解，行為不變）；
  F-2 undo/redo 不回滾 maxTile／里程碑已標註（補註解，行為不變）；G-3 README Features 補齐
  （Daily／per-player／里程碑慶祝／分享）＋dependency pin 註記；D-2 Semantics 用戶決定不做（→F-9）、
  D-1／D-5 降低優先（focus on Android，無 Win/Web 出版規劃）。明細在 CHANGELOG。
* **2026-12-14 G-1／G-2／D-3／D-4 結案**（程式＋測試，fix commit `f3f28ef`；明細在 CHANGELOG）：
  G-1 `.gitignore` 加 `coverage/`；G-2 刪 gradle 範本 TODO 註解；
  D-3 三處硬編碼 `Colors.grey[700]`（Best／moves／滑動提示）改走 `colorScheme.onSurfaceVariant`
  （深色 3.02:1 → 跟主題色），棋盤 grey[400]/[300] 刻意保留經典配色＋補註解；
  D-4 `_scrim` 內容包 `FittedBox(scaleDown)`。測試：D-3 一支修前紅（stash 實測）；D-4 一支是**守門**——
  320×640＋textScale 1.3 的額度內容實際不溢出（修前也綠），價值在補上「之前沒有測試走過破局遮罩」的路徑，
  真風險判定留 D-6 實機。
* **2026-12-14 兩筆 commit 訊息重寫**（用戶明確同意換 hash）：快照三行與 TODO 對帳兩筆的訊息寫「2026-11-13」、
  實際發生於 2026-12-14——`77175c1→b40aadf`、`874ba3f→be87382`（排行榜改造 `2c67ba5` 訊息沒有日期、未動）。
  其間 descendant 的 hash 也隨之位移（`393febe→3d58c2f`、`dafbb1f→8045f7c`、`365efe6→731af34`、本次修復 `f3f28ef`）；
  舊歷史在 `refs/original/refs/heads/main`，可救回、看順眼可 `git update-ref -d refs/original/refs/heads/main` 清掉。
* **2026-12-14 B-1／H-1／H-3 結案**（fix commit，各附一支修前紅、修後綠的復現測試；明細在 CHANGELOG）：
  B-1 `gamesPlayed` 無中生有 → `++` 搬出 `_initializeGame`（`started` 參數），只有「真的開了一局」的呼叫點計；
  H-3 損毀提示壓掉寫入失敗 → `lastError` 只記寫入失敗（`loadPlayers` 不再寫它）、`_notifySaveFailure`
  拆兩旗標各管各的重設、寫入失敗優先；H-1 活 stats 落盤 → 照 TODO 傾向**認了**：`_persist` 加註解
  「stats 是活物件、落盤值是回呼執行當下的」，不加 copy 方法。
  另校正本檔與 CHANGELOG 的日期標籤：先前兩筆 commit（77175c1 快照三行／874ba3f TODO 對帳）訊息文字寫「2026-11-13」，
  實際工作發生於 **2026-12-14**（排行榜改造那筆 2c67ba5 訊息沒有日期、從未錯標）。這兩筆訊息已於 2026-12-14 經用戶同意重寫，
  hash 隨之更動：`77175c1→b40aadf`、`874ba3f→be87382`（明細見「訊息重寫」條）。
* **2026-12-14 TODO 對帳重整**（純文件）：A-1…A-6 全數已完成——`8e0f106`（`_persist` 鏈隔離）、`2ce44b9`（玩家 key 排程當下定型）、
  `be3d4d0`（`current_player` 不見退回 `players.first`）、`88e98f0`＋`d6151af`（players 損毀不歸零、不造幽靈玩家）、
  `1d94462`（Daily 破局 Play Again 回普通局）、`f5621db`＋`92c939b`（寫入失敗不靜默、setString false 也算失敗），測試全在；
  C-1…C-3 已完成（`5832ad3` 設定頁測試、`2e0c2c9` addPlayer 正規化、`c6a6210` 損毀清單測試等）；
  G-4 已完成（`1.1.0+2` ＋ CHANGELOG ＋ 設定頁顯示 v1.1，比原本提的 lazy 版多做顯示）。C-4（fix commit 附復現測試）是慣例不是待辦 → 併進檔首慣例行。
  這批 A／C 修復明細已補記進 CHANGELOG「2026-11-11 Code review 修正」條的「同日跟進（下午）」小節（本來沒入檔，當日修復晚於該條目撰寫時間）。
* **G-5 結案（①③已處理；②的「83 MiB 過時」講錯、「實測 110 MiB」是骯髒狀態的快照）**：
  ① 備份路徑——AGENTS.md 已改寫（「開發機上一把鑰都沒有、鑰在 Windows 機＋GitHub secrets」）；
  ③ jni pin 結論——AGENTS.md「Dependency pins」已寫「唯一解是 pin」。② 聲稱「AGENTS.md 的 ≈83 MiB 過時、實測 110 MiB」：
  **2026-12-14 複測——clean build 的 debug APK（arm64）＝ 87.6 MB ≈ 83.6 MiB，AGENTS.md 是對的**；
  「110 MiB」也真實存在過，且**機制已查明**（同日再實測）：增量 build（有改 Dart 程式碼時）＝ 110.4 MB ≈ 105 MiB，
  `flutter clean` 後回到 83.6 MiB。兩者的內容逐筆一致（532 個 entry 的壓縮後大小全同、只差 kernel_blob 本身的程式碼差異），
  差的是 **zip 死空間**：增量打包就地替換 kernel_blob.bin、舊的 ~22.8 MB 資料塊沒被回收——純檔案大小問題、不是內容回歸。
  尺寸敏感的記錄以 clean build 為準。
* **E Telegram 家庭排行榜（讀取面）**：實作過（`c2cc0e4`／`be45572`）→ 2026-12-14 依用戶決定撤回（不會天天很多人玩、daily 意義不大），
  排行榜改本地逐局歷史（CHANGELOG「排行榜改造」條）；**2026-12-15 讀取面以「跨機歷史同步」回歸**（設定頁「同步」按鈕、無 daily、手動觸發）。只留「必守的三條」在 E 節給送分面；架構／實測／驗收記錄以 git log 與 CHANGELOG 為準。
* **jni on aarch64 主機**：pin（`shared_preferences_android 2.4.28` ＋ `path_provider_android 2.2.23`）
  就是**唯一解**，不是權宜之計。HEAD 實測：`flutter build apk --debug --target-platform android-arm64`
  **通過**、3.4 s、110 MiB，`pubspec.lock` **無 jni**（share_plus 13.3.1 這版不吃 jni）。規則見 AGENTS.md「Dependency pins」。
* **Codecov**：`CODECOV_TOKEN` 已設 → 原 review 的 P-7 不成立。（`flutter test --coverage` 已補，lcov 不再空上傳。）
* **`dependency_overrides` 維持 committed 全域**：d2048 是唯一做完 Built-in Kotlin 的案，
  `shared_preferences_android 2.4.8` 會在 configuration 就被 AGP 9 擋 → **不是純主機限制**，
  搬進 gitignored 反而讓 CI 直接紅。只在 README 標一句（G-3）。
* **Built-in Kotlin 遷移**：已完成；證據（`PROBE KGP_APPLIED` 與「AGP 不升 9.5」的決定）在
  CHANGELOG「2026-11-09」條——原 TODO 那 60 行背景與之重複，故刪。
* **詳細 review 依據**：`review.md`（2026-11-11，read-only，一個檔案都沒改；**2026-12-15 全 20 條處置完畢後刪除**。
  實測過：`analyze` 全淨、`flutter test` 27/27、coverage 72.5%、`gen-l10n` 零 diff、4 支 arb 各 51 key 無脫節、`git status` 乾淨。
