import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';

/// Texts of the messages page (English only, like [AdminText]).
abstract final class PushPageText {
  static const intro =
      'A notification on every Android phone that uses the chosen language. '
      'It goes out at 4:40 PM Bangladesh time. Try it in the staging panel '
      'first.';

  static const everyone = 'Everyone';
  static const audience = 'Who gets it';
  static String only(PushLanguage l) => '${language(l)} only';
  static String language(PushLanguage l) => switch (l) {
    PushLanguage.bn => 'Bangla',
    PushLanguage.en => 'English',
  };
  static String title(PushLanguage l) => 'Title in ${language(l)}';
  static String body(PushLanguage l) => 'Message in ${language(l)}';
  static String tooLong(int max) => 'At most $max characters';

  static const opens = 'A tap opens';
  static String screen(PushScreen? s) => switch (s) {
    null => 'The app',
    PushScreen.timetable => 'Ramadan timetable',
    PushScreen.quran => 'Quran',
    PushScreen.khatm => 'Khatm planner',
    PushScreen.tracker => 'Tracker',
    PushScreen.duas => 'Duas',
    PushScreen.laylatulQadrDua => 'Laylatul Qadr dua',
    PushScreen.qibla => 'Qibla',
    PushScreen.tasbih => 'Tasbih',
    PushScreen.settings => 'Settings',
  };

  static const queue = 'Queue message';
  static const queueTitle = 'Queue this message?';
  static const queueWarning = "Once it has been sent it can't be taken back.";
  static const withdraw = 'Withdraw';
  static const openSending = 'Open sending page';

  static String stateTitle(PushState s) => switch (s) {
    PushState.queued => 'Waiting to be sent',
    PushState.sending => 'Sending has started',
    PushState.sent => 'The last message was sent',
    PushState.withdrawn => 'The last message was withdrawn',
    PushState.failed => "The last message didn't go out properly",
  };
  static const queuedBody =
      'To send it sooner, open the sending page and choose “Run workflow” '
      'between 9 AM and 5:30 PM.';
  static const sendingBody =
      "The job hasn't finished. If it stopped, its next run says so here; it "
      'never sends a message twice.';

  /// The whole message, to read once more before it goes out.
  static String summary(PushMessageDraft m) => [
    for (final l in PushLanguage.values)
      if (m.texts[l] case final t?)
        '${language(l)}: ${t.title.trim()}\n${t.body.trim()}',
    '$opens: ${screen(m.screen)}',
  ].join('\n\n');
}
