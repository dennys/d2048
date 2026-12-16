# AGENTS.md — d2048

給 AI 編碼代理（及人類貢獻者）的專案指南，動工前請完整閱讀。
本檔只記 **d2048 專有**的規則；跨案共用的規則（git commit 本地不 push、repo 文件用詞、
aarch64 建置限制、AGP／Gradle 版本等）在上層共用 AGENTS.md。兩邊的差別：共用檔不進版控，
本檔會進（public repo）——所以一律用中性稱呼，不寫機器名／內網 IP／帳號路徑。

## Dependency pins（aarch64 workaround）

- `pubspec.yaml` 的 `dependency_overrides`（committed、全域）：`shared_preferences_android 2.4.28` ＋
  `path_provider_android 2.2.23`——「無 KGP 且無 jni」的最後版本。AGP 9 built-in Kotlin 之後，
  套 KGP 的舊版 plugin（如 shared_preferences_android 2.4.8）在 configuration 階段就被擋；
  2.5.x 又走 jni → 只能釘 2.4.28。
- 別隨手拿掉；只為 Linux/aarch64 開發機存在，x86-64 機器／CI 不需要。

## 工作慣例

- 修 bug 的 commit 都要附重現測試：先確認未修時測試是紅的、修完轉綠。
