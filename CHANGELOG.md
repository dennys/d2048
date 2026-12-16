# d2048 CHANGELOG

歸檔區：每個變化一行摘要。**細節看 `git log`（權威）與程式碼註解**；「明確不做」清單在 TODO.md F 組。
2026-12-15 精簡重寫：舊版每條帶完整理由、驗收數字與教訓，個人專案不需要——舊內容全在 git 歷史裡。

---
## 2026-12-15
- 快照清單對話框加寬（inset 40→16、上限 340→420、ListTile gap 16→8）：日期不再擠兩行＋復現測試
- review.md 全 20 條處置完畢後刪除；末三條：H-5 fix＋測試、H-6／F-2 補註解
- G-3 README Features 補齊；D 組調整：D-2 Semantics 用戶決定不做（→F-9）、D-1／D-5 降優先（focus Android）
- 留檔 nit（review F-2 殘留）：玩家無改名／刪除、玩家數無上限——暫不立項，有需要再撿
- 設定頁新增「備份與還原」：匯出 JSON（分享）＋匯入非破壞性合併（新玩家加入、既有 stats/bestScores 不覆蓋、快照與歷史去重；絕不含 Telegram 憑證）。格式文件見 README「Backup & restore」。
- Telegram 讀取面回歸（跨機歷史同步、無 daily）：設定頁「同步」按鈕抓頻道預覽頁（匿名、免 token）→ 非破壞性合併進本地 game_history（玩家名空白正規化去重、上限 1000 丟最老）；解析守衛＝頁面有 v2 行卻解出 0 筆時報錯、不裝成沒有新記錄。
- README Features 精簡（用戶決定）：移除里程碑慶祝與成績分享兩行、Telegram 存檔行上移
- 版本號 1.1.0+2 → **1.2.0+3**；設定頁版號同步 v1.2（build 號隨版號遞增的慣例延續）

## 2026-12-14
- 排行榜改造：撤 Telegram 家庭榜讀取面、改本地逐局榜（期間×格數篩選）；設定頁版號 v1.1
- 快照清單三行版面（名稱／分數·格數／帶年日期）＋✏️ 改名
- B-1 局數灌水（只有真開新局才計 gamesPlayed）、H-3 寫入失敗提示優先於清單損毀提示
- D-3 深色對比（三處硬編碼灰→主題色）、D-4 破局／過關遮罩 FittedBox、G-1／G-2 收尾
- commit 訊息重寫（用戶同意換 hash）：77175c1→b40aadf、874ba3f→be87382；日期標籤 11-13→12-14 校正

## 2026-11-11 ～ 11-12
- Telegram 頻道整合（TODO E 節）：讀 t.me/s 公開頻道分數、與本機合併、離線快取＋逐局自動送分；讀取面 12-14 已撤、只剩送分存檔

## 2026-11-11
- Code review 修正：15 項→修 13、駁回 2（玩家選單吃既有名、切玩家未等 _pending、ui.Image 未 dispose、跨午夜 daily…）
- SharedPreferences 寫入失敗不再靜默（SnackBar 提示；不做重試佇列——下一手成功寫入自然覆蓋）
- 下午 A 組 6 項（會吃資料／會崩）：存檔失敗鏈、自動存檔玩家 key 排程當下定型、損毀存檔留原始字串…

## 2026-11-10
- 功能一批：動畫、undo 計數、格數選擇、四國語言；自動存檔、命名快照、最高分（per-size）、過關偵測、redo、震動、統計
- 功能 backlog 5 項：per-player profiles、每日排行榜、里程碑慶祝、成績分享（share_plus）、本地排行榜
- 兩輪 read-only review 全清（REVIEW.md 14＋16 項，檔已併入後刪除）：方向穿越、undo 過關鎖死、存檔格式相容、leaderboard dialog 崩潰…
- Linux/aarch64 build 修復（AGP 9 built-in Kotlin 下的 plugin 釘選）；CI signing（release APK 不再 debug 簽）；_swipe／_mergeLine 去重 −88 行
- 誤判記錄：對角拖動不會動兩次（pan 鎖方向）——舊 double-handler 是對的，C-1 測試守著

## 2026-11-09
- Built-in Kotlin 遷移（d2048 端完成）：刪 KGP plugin；AGP 決定不升 9.5（Flutter 工具鏈釘 AGP 9.1.0／KGP 2.4.0）
- 證據（TODO.md 引用此條）：init script PROBE——builtInKotlin=true → KGP_APPLIED=false；實測 debug APK 73.6 MiB 與遷移前同大
