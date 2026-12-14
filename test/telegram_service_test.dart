import 'package:d2048/telegram_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeChannel', () {
    test('strips @ and accepts valid usernames', () {
      expect(TelegramService.normalizeChannel(' @d2048_family '), 'd2048_family');
      expect(TelegramService.normalizeChannel('abcde'), 'abcde');
    });

    test('empty means unset; invalid returns null', () {
      expect(TelegramService.normalizeChannel('  '), '');
      expect(TelegramService.normalizeChannel('1abcdef'), isNull);
      expect(TelegramService.normalizeChannel('abc'), isNull);
      expect(TelegramService.normalizeChannel('a/b/c d'), isNull);
    });
  });

  test('gameMessage collapses whitespace in the player name', () {
    expect(
      TelegramService.gameMessage(
        id: 'abc123',
        date: 20261111,
        size: 4,
        player: ' Mom  Li ',
        score: 1234,
      ),
      'd2048 v2 abc123 20261111 4 Mom Li 1234',
    );
  });

  test('parseGames extracts only well-formed game lines and dedupes by id', () {
    const html = '''
<div class="tgme_widget_message_text js-message_text" dir="auto">d2048 v2 a1 20261111 4 Dad 2048</div>
<div class="tgme_widget_message_text js-message_text" dir="auto">hello &amp; bye</div>
<div class="tgme_widget_message_text js-message_text" dir="auto">d2048 daily 20261111 Old 3</div>
<div class="tgme_widget_message_text js-message_text" dir="auto">d2048 v2 a2 20261111 5 Bob 3<br>x</div>
<div class="tgme_widget_message_text js-message_text" dir="auto">d2048 v2 a3 20261111 4 Kid &amp; Co 512</div>
<div class="tgme_widget_message_text js-message_text" dir="auto">d2048 v2 a1 20261111 4 Dad 2048</div>
''';
    final games = TelegramService.parseGames(html);
    expect(games.length, 2);
    expect(games[0].id, 'a1');
    expect(games[0].player, 'Dad');
    expect(games[0].score, 2048);
    expect(games[1].player, 'Kid & Co');
    expect(games[1].size, 4);
    expect(games[1].score, 512);
  });

  test('newGameId returns distinct ids', () {
    final ids = {for (var i = 0; i < 100; i++) TelegramService.newGameId()};
    expect(ids.length, 100);
  });
}
