import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:intl/intl.dart';

/// Texts of the banner page (English only, like [AdminText]).
abstract final class BannerText {
  static const intro =
      "A short message on everybody's Home, in the app and on the web. Each "
      'person can close it.';

  static const nowTitle = 'On Home now';
  static const nowNone = 'No message.';
  static const remove = 'Take it away';
  static const removeTitle = 'Take the message away?';
  static const removeBody = 'It disappears after the next publishing.';

  static const newTitle = 'New message';
  static const bn = 'Text in Bangla';
  static const en = 'Text in English (optional)';
  static const enHelp = 'Without it, everyone sees the Bangla text.';
  static const tooLong = 'At most ${HomeBanner.maxLength} characters';
  static const howLong = 'Show it for';
  static String duration(int? days) => switch (days) {
    null => 'No end',
    1 => '1 day',
    7 => '1 week',
    _ => '$days days',
  };
  static String until(DateTime? day) => day == null
      ? 'Shown until you take it away'
      : 'Shown until the end of ${DateFormat('d MMM y', 'en').format(day)}';

  static const queue = 'Queue message';
  static const queueTitle = 'Queue for publishing?';
  static const replaces = 'It replaces the message on Home now.';

  static String? stateTitle(RequestState s) => switch (s) {
    RequestState.queued => 'Waiting to be published',
    RequestState.publishing => 'Publishing has started',
    RequestState.refused => 'The job refused the last request',
    RequestState.published || RequestState.withdrawn => null,
  };

  static List<String> lines(HomeBanner b) => b.isNone
      ? const ['Takes the message away.']
      : [
          'Bangla: ${b.bn.trim()}',
          if (b.en.trim().isNotEmpty) 'English: ${b.en.trim()}',
          until(b.until),
        ];
}
