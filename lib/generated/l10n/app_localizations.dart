import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoCount.
  ///
  /// In en, this message translates to:
  /// **'Undo ×{count}'**
  String undoCount(int count);

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game Over!'**
  String get gameOver;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @swipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe to move tiles. Merge same numbers to get 2048!'**
  String get swipeHint;

  /// No description provided for @selectBoardSize.
  ///
  /// In en, this message translates to:
  /// **'Board size'**
  String get selectBoardSize;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get followSystem;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @traditionalChinese.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get traditionalChinese;

  /// No description provided for @simplifiedChinese.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get simplifiedChinese;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @best.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get best;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @youWin.
  ///
  /// In en, this message translates to:
  /// **'You win!'**
  String get youWin;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @saveSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Save snapshot'**
  String get saveSnapshot;

  /// No description provided for @renameSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Rename snapshot'**
  String get renameSnapshot;

  /// No description provided for @loadSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Snapshots'**
  String get loadSnapshot;

  /// No description provided for @snapshotName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get snapshotName;

  /// No description provided for @noSnapshots.
  ///
  /// In en, this message translates to:
  /// **'No snapshots yet'**
  String get noSnapshots;

  /// No description provided for @snapshotLimit.
  ///
  /// In en, this message translates to:
  /// **'Snapshot limit ({limit}) reached'**
  String snapshotLimit(int limit);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get gamesPlayed;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @maxTile.
  ///
  /// In en, this message translates to:
  /// **'Best tile'**
  String get maxTile;

  /// No description provided for @totalMerges.
  ///
  /// In en, this message translates to:
  /// **'Total merges'**
  String get totalMerges;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @whoIsPlaying.
  ///
  /// In en, this message translates to:
  /// **'Who\'s playing?'**
  String get whoIsPlaying;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'New player name'**
  String get addPlayer;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// No description provided for @noScores.
  ///
  /// In en, this message translates to:
  /// **'No scores yet'**
  String get noScores;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Share text'**
  String get shareText;

  /// No description provided for @shareScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Share screenshot'**
  String get shareScreenshot;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your game (out of storage?). This round may not be kept.'**
  String get saveFailed;

  /// No description provided for @dataBroken.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the player list (saved data is damaged). Nothing was overwritten.'**
  String get dataBroken;

  /// No description provided for @telegramSection.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get telegramSection;

  /// No description provided for @telegramChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel (@username)'**
  String get telegramChannel;

  /// No description provided for @telegramToken.
  ///
  /// In en, this message translates to:
  /// **'Bot token (optional)'**
  String get telegramToken;

  /// No description provided for @telegramHelp.
  ///
  /// In en, this message translates to:
  /// **'The channel must be public. Leave the token empty to send scores via the share sheet.'**
  String get telegramHelp;

  /// No description provided for @telegramTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get telegramTest;

  /// No description provided for @telegramTestOk.
  ///
  /// In en, this message translates to:
  /// **'Connection OK'**
  String get telegramTestOk;

  /// No description provided for @telegramTestFail.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get telegramTestFail;

  /// No description provided for @telegramSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get telegramSync;

  /// No description provided for @telegramSyncOk.
  ///
  /// In en, this message translates to:
  /// **'Synced {count} new games'**
  String telegramSyncOk(int count);

  /// No description provided for @telegramSyncFail.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get telegramSyncFail;

  /// No description provided for @telegramInvalidChannel.
  ///
  /// In en, this message translates to:
  /// **'Invalid channel name (5+ letters, digits or _, starting with a letter)'**
  String get telegramInvalidChannel;

  /// No description provided for @sendToTelegram.
  ///
  /// In en, this message translates to:
  /// **'Send to Telegram'**
  String get sendToTelegram;

  /// No description provided for @telegramSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to Telegram'**
  String get telegramSent;

  /// No description provided for @telegramNoGame.
  ///
  /// In en, this message translates to:
  /// **'Finish a game first'**
  String get telegramNoGame;

  /// No description provided for @telegramSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send to Telegram'**
  String get telegramSendFailed;

  /// No description provided for @backupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupSection;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'Exports players, stats, best scores, snapshots and leaderboard history — not settings, in-progress games or the Telegram token. Restart the app after importing.'**
  String get backupHelp;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportBackup;

  /// No description provided for @exportBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup file shared'**
  String get exportBackupDone;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importBackup;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Paste backup JSON'**
  String get importHint;

  /// No description provided for @importResult.
  ///
  /// In en, this message translates to:
  /// **'Imported {players} players, {snapshots} snapshots, {history} history rows (skipped {skipped} duplicates)'**
  String importResult(int players, int snapshots, int history, int skipped);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @importWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Imported, but writing to storage failed'**
  String get importWriteFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
