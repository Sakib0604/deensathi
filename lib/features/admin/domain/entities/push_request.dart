/// Who a message can go to. The app's phones only tell Google their
/// language, never their district.
enum PushLanguage {
  bn,
  en;

  String get topic => 'lang-$name';
}

/// The screens a message can open; `firebase/push_screens.json`, which the
/// job reads, has the same list (a test compares them).
enum PushScreen {
  timetable('/timetable'),
  quran('/quran'),
  khatm('/khatm'),
  tracker('/tracker'),
  duas('/duas'),
  laylatulQadrDua('/duas/laylatul-qadr'),
  qibla('/qibla'),
  tasbih('/tasbih'),
  settings('/settings');

  const PushScreen(this.route);

  final String route;

  static PushScreen? fromRoute(Object? route) {
    for (final s in values) {
      if (s.route == route) return s;
    }
    return null;
  }
}

class PushText {
  const PushText({this.title = '', this.body = ''});

  /// Longer texts are cut off on many phones. Counted like the rules and the
  /// job do.
  static const int maxTitle = 100;
  static const int maxBody = 400;

  final String title;
  final String body;

  bool get isTitleTooLong => title.trim().length > maxTitle;
  bool get isBodyTooLong => body.trim().length > maxBody;
  bool get isReady =>
      title.trim().isNotEmpty &&
      body.trim().isNotEmpty &&
      !isTitleTooLong &&
      !isBodyTooLong;

  PushText copyWith({String? title, String? body}) =>
      PushText(title: title ?? this.title, body: body ?? this.body);
}

/// A message to write: a language without a text isn't sent to.
class PushMessageDraft {
  const PushMessageDraft({required this.texts, this.screen});

  final Map<PushLanguage, PushText> texts;

  /// What a tap opens; null just opens the app.
  final PushScreen? screen;

  bool get isReady => texts.isNotEmpty && texts.values.every((t) => t.isReady);
}

enum PushState {
  queued,

  /// The job has started. It never sends the same message twice.
  sending,
  sent,
  withdrawn,
  failed,
}

/// The newest message and how far it got.
class PushRequest {
  const PushRequest({
    required this.message,
    required this.state,
    required this.at,
    this.problem,
  });

  final PushMessageDraft message;
  final PushState state;
  final DateTime at;

  /// What the job says went wrong.
  final String? problem;

  bool get isWaiting => state == PushState.queued || state == PushState.sending;
}
