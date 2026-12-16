# d2048

[![GitHub Actions](https://github.com/dennys/d2048/actions/workflows/github_action.yaml/badge.svg)](https://github.com/dennys/d2048/actions/workflows/github_action.yaml)
[![codecov](https://codecov.io/gh/dennys/d2048/graph/badge.svg?token=AoyO8vBWZX)](https://codecov.io/gh/dennys/d2048)

A 2048 puzzle game built with Flutter. Swipe to slide and merge tiles.

![d2048 screenshot](docs/screenshot.png)

## Features

- Undo / redo
- Board sizes 4×4 to 8×8
- Daily challenge: a seeded 4×4 game every day — the same start for everyone
- Multiple named players, each with their own board, stats and snapshots
- Milestone celebration when reaching 1024 / 2048 / 4096
- Share a finished game as text or screenshot
- Optional Telegram auto-post of every finished game to a public channel (archive)
- Named board snapshots (save / rename / load / delete)
- Haptics on merge (optional)
- Lifetime stats (games, wins, max tile, merges)
- Local leaderboard of finished games, filterable by period
  (today / week / month / year / all) and board size
- Localization: English, 繁體中文, 简体中文
- Light / dark theme

## Run

```
flutter pub get
flutter run
```

## Build (Android)

arm64-only APK (a universal APK would bundle two extra engine copies). The APK
contains only the arm64-v8a engine, so it will not launch on x86-64 emulators
or x86 devices — use an arm64 emulator or a real device.

```bash
flutter build apk --debug   --target-platform android-arm64
flutter build apk --release --target-platform android-arm64
```

CI (`.github/workflows/github_action.yaml`) runs analyze, tests, and builds
debug + release APKs.

`dependency_overrides` in `pubspec.yaml` pins `shared_preferences_android` to
2.4.28 and `path_provider_android` to 2.2.23 — newer versions of these plugins
add a native (JNI) build step that this project avoids. The pins are committed,
so release builds include them as well.

### Signing

Without a keystore, the release APK falls back to the debug signature. Each CI
runner generates its own debug key, so signatures differ per build and Android
refuses in-place upgrades; the artifact is named `-debugsigned` to make this
explicit. To sign properly, provide `android/app/{d2048.keystore,key.properties}`
or the CI secrets `KEYSTORE_B64` / `KEY_PROPERTIES` (shared with dNeko / dHealth).
Use one keystore for release — rotating it later breaks in-place upgrades.

## Telegram auto-send (optional)

Every finished game can be posted to a public Telegram channel as a family
archive. The in-app leaderboard is local (finished games recorded on the
device, ranked by period and board size). **Sync** merges recent games
posted from other devices into the local history (append-only, deduplicated;
the channel is never modified); **Test** only checks connectivity.

### Setup

1. **Create a public channel** in Telegram and give it a username, e.g. `@my_family_2048`.
   The Test button reads the public channel page, so it must be public.
2. **Optional, for automatic sending:** create a bot with
   [@BotFather](https://t.me/BotFather) (`/newbot`) and copy its token.
   Add the bot to the channel as an administrator with the *Post Messages*
   permission.
3. In the app, open **Settings → Telegram** and enter:
   - **Channel**: the channel username (`@my_family_2048`, or the bare name).
   - **Bot token** (optional): the token from BotFather.
4. Tap **Test** to check the channel (and the token, if given).

The token is stored in plain text in the app's local preferences on the device,
and is only sent to `api.telegram.org`.

### Usage

- **Send automatically:** when a game ends and a bot token is set, the game is
  posted to the channel. Each game has a unique id, so re-sending is safe and
  duplicates are ignored. Messages have the form
  `d2048 v2 <id> <yyyymmdd> <size> <name> <score>`.
- **Send manually:** **Send to Telegram** in the share dialog re-sends the most
  recently finished game. Without a token, it opens the system share sheet
  instead, so you can paste the text into the channel yourself.
- **Sync across devices:** **Sync** in Settings → Telegram fetches the
  channel's public preview page (anonymous — no bot token needed) and appends
  games you don't have yet to the local history, so the leaderboard also shows
  everyone's recent games from other devices. Nothing is deleted or
  overwritten; rows already present (same date / size / name / score) are
  skipped. Manual only — nothing happens automatically.
- Failed sends show an error message and are not retried.

### Limitations

- The Test and Sync buttons rely on Telegram's public web page (`t.me/s/<channel>`).
  If Telegram changes that page layout, they may fail until the app is updated.
  Sync additionally reports a parse failure (instead of silently claiming “no
  new games”) when the page still contains game lines it cannot extract.
- The preview page only shows **recent** messages — Sync merges recent games
  across devices, not the channel's full history; games that have scrolled off
  the page can no longer be fetched.
- The game date is the local date when the game ended, so players in different
  time zones may see different dates near midnight.
- Release builds need network access: the Android `INTERNET` permission is
  declared in the manifest.

## Backup & restore

Settings → **Backup & restore**:

- **Export** writes a JSON file (`d2048-back-YYYYMMDD.json`) to the system
  temp directory and opens the share sheet. It contains every player with
  their stats, best scores, snapshots, plus the leaderboard history — but
  **not** app settings, in-progress games or the Telegram token (a shareable
  export must never carry secrets).
- **Import** pastes such a file back in. The merge is non-destructive: new
  player names are added, an existing player's stats and best scores are
  kept, snapshots are deduplicated by name + timestamp and history rows are
  deduplicated. Nothing is ever deleted; in-progress games and settings are
  not touched. Restart the app afterwards so the open screens pick the data
  up.

The file format (schema 1):

```json
{
  "app": "d2048",
  "schema": 1,
  "exportedAt": "2026-12-15T10:00:00.000",
  "players": ["Amy", "Bob"],
  "perPlayer": {
    "Amy": {
      "stats": {"gamesPlayed": 3, "wins": 1, "maxTile": 512, "totalMerges": 40},
      "bestScores": {"4": 1024},
      "snapshots": [
        {
          "name": "my board",
          "boardSize": 4,
          "tiles": [{"id": 1, "value": 2, "row": 0, "col": 0}],
          "score": 100,
          "savedAt": 1767225600000
        }
      ]
    },
    "Bob": {
      "stats": {"gamesPlayed": 0, "wins": 0, "maxTile": 0, "totalMerges": 0},
      "bestScores": {},
      "snapshots": []
    }
  },
  "gameHistory": [
    {"date": 20261201, "size": 4, "player": "Amy", "score": 100}
  ]
}
```

## Records

In-progress work: [TODO.md](TODO.md). Completed work: [CHANGELOG.md](CHANGELOG.md).